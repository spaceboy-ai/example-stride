import { GqlResolvers } from "../../../../generated/GraphqlResolverTypes.js"
import { AccountInvitation } from "../../../Services/Identity/AccountInvitationTable.js"
import { accountService } from "../../../Services/Identity/AccountService.js"
import { teamService } from "../../../Services/Identity/TeamService.js"
import { resetTestPersonaSession } from "../../../Services/Identity/TestSession.js"
import { userService } from "../../../Services/Identity/UserService.js"
import { RpcError } from "../../../Utils/RpcError.js"
import { GraphqlRequestContext } from "../../GraphqlServer.js"
import { memberOnly, operatorOnly, ownData, RootFieldAuthorization } from "../../GraphqlAuthorization.js"

function requireAppUser(context: GraphqlRequestContext): { userId: string } {
    const userId = context.principal?.userId
    if (userId === undefined) {
        throw new RpcError("UNAUTHENTICATED", "The request has no authenticated application user.")
    }
    return { userId }
}

async function invitationShape(invitation: AccountInvitation, context: GraphqlRequestContext) {
    return {
        id: invitation.id,
        email: invitation.email,
        invitedBy: await context.userDataloader.load(invitation.invitedByUserId),
        createdTime: invitation.rowCreatedAt,
        expiresTime: invitation.expiresAt,
    }
}

export const userResolvers: GqlResolvers = {
    Query: {
        currentUser: async (_parent, _args, context) => {
            const userId = context.principal?.userId
            if (userId === undefined) {
                throw new RpcError("UNAUTHENTICATED", "The request has no authenticated application user.")
            }
            return await context.userDataloader.load(userId)
        },

        // Accounts as teams (TeamService; docs/authorization.md).
        accountMembers: async (_parent, _args, context) => {
            const user = await context.userDataloader.load(requireAppUser(context).userId)
            const members = await teamService.listMembers(user.accountId)
            return members.map((member) => member.user)
        },

        accountInvitations: async (_parent, _args, context) => {
            const invitations = await teamService.listInvitations({
                actingUserId: requireAppUser(context).userId,
            })
            return await Promise.all(invitations.map((invitation) => invitationShape(invitation, context)))
        },

        accountInvitationPreview: async (_parent, { token }, context) => {
            const preview = await teamService.previewInvitation({
                actingUserId: requireAppUser(context).userId,
                token,
            })
            return { ...preview, expiresTime: preview.expiresAt }
        },

        users: async (_parent, { input }) => {
            return await userService.listUsers({
                connection: input.connection,
                filters: input.filters,
            })
        },
    },

    Mutation: {
        createUser: async (_parent, { input }) => {
            return await userService.createUser({
                idempotencyKey: input.idempotencyKey,
                fields: input.fields,
            })
        },

        updateUser: async (_parent, { input }, context) => {
            return await userService.updateUser({
                objectId: input.objectId,
                idempotencyKey: input.idempotencyKey,
                actor: await context.actor(),
                fields: input.fields,
            })
        },

        inviteToAccount: async (_parent, { input }, context) => {
            const link = await teamService.invite({
                actingUserId: requireAppUser(context).userId,
                email: input.email,
            })
            return {
                invitation: await invitationShape(link.invitation, context),
                acceptUrl: link.acceptUrl,
                emailSent: link.emailSent,
            }
        },

        acceptAccountInvitation: async (_parent, { input }, context) => {
            const user = await teamService.accept({
                actingUserId: requireAppUser(context).userId,
                token: input.token,
                leaveCurrentAccount: input.leaveCurrentAccount,
            })
            context.userDataloader.clear(user.id)
            return user
        },

        revokeAccountInvitation: async (_parent, { input }, context) => {
            await teamService.revokeInvitation({
                actingUserId: requireAppUser(context).userId,
                invitationId: input.objectId,
            })
            return true
        },

        removeAccountMember: async (_parent, { input }, context) => {
            await teamService.removeMember({
                actingUserId: requireAppUser(context).userId,
                userId: input.userId,
            })
            return true
        },

        setAccountMemberRole: async (_parent, { input }, context) => {
            const user = await teamService.setMemberRole({
                actingUserId: requireAppUser(context).userId,
                userId: input.userId,
                role: input.role,
            })
            context.userDataloader.clear(user.id)
            return user
        },

        renameAccount: async (_parent, { input }, context) => {
            const { userId } = requireAppUser(context)
            await teamService.renameAccount({ actingUserId: userId, name: input.name })
            const user = await context.userDataloader.load(userId)
            return await accountService.getAccountByIdOrThrow(user.accountId)
        },

        leaveAccount: async (_parent, _args, context) => {
            const user = await teamService.leave({ actingUserId: requireAppUser(context).userId })
            context.userDataloader.clear(user.id)
            return user
        },

        resetTestPersona: async (_parent, _args, context) => {
            await resetTestPersonaSession(context.principal)
            return true
        },
    },

    User: {
        // Field resolvers hydrate relations via per-request dataloaders; the
        // parent row only carries accountId.
        account: async (user, _args, context) => {
            return await context.accountDataloader.load(user.accountId)
        },
        createdTime: (user) => user.rowCreatedAt,
        avatarUploadId: (user) => user.avatarUploadId ?? undefined,
        // Read loosely: a refreshed project's own Data/Identity/User.ts may not
        // declare the column yet (then personas still never appear in lists).
        isTestPersona: (user) => (user as { isTestPersona?: boolean }).isTestPersona === true,
        // Read loosely for the same reason (migration 20261209T120000 adds it).
        accountRole: (user) => (user as { accountRole?: "OWNER" | "MEMBER" }).accountRole ?? "OWNER",
    },
}

/**
 * Who may call each root field (docs/authorization.md); enforced by the gate
 * in GraphqlServer.ts before any resolver here runs.
 */
export const userAuthorization: RootFieldAuthorization = {
    Query: {
        currentUser: ownData({ guests: true }),
        users: operatorOnly(),
        // The caller's own account (TeamService). memberOnly, not accountData,
        // so a project's older GraphqlAuthorization.ts keeps compiling.
        accountMembers: memberOnly("teamService.listMembers: the caller's own account"),
        accountInvitations: memberOnly("teamService.listInvitations: an owner of the caller's account"),
        // Only the invited address, signed in (TeamService).
        accountInvitationPreview: ownData(),
    },
    Mutation: {
        createUser: operatorOnly(),
        inviteToAccount: memberOnly("teamService.invite: an owner of the caller's account"),
        // The token is the proof of the invitation; TeamService.accept also
        // requires the caller's email to be the invited address.
        acceptAccountInvitation: ownData(),
        revokeAccountInvitation: memberOnly(
            "teamService.revokeInvitation: an owner of the invitation's account",
        ),
        removeAccountMember: memberOnly("teamService.removeMember: an owner of the member's account"),
        setAccountMemberRole: memberOnly("teamService.setMemberRole: an owner of the member's account"),
        renameAccount: memberOnly("teamService.renameAccount: an owner of the caller's account"),
        leaveAccount: ownData(),
        updateUser: memberOnly("userService.updateUser: your own user, or an operator"),
        // The caller's own persona user only; TestSession.resetTestPersonaSession
        // refuses anything but a development test session.
        resetTestPersona: ownData(),
    },
}
