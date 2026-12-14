import { GqlResolvers } from "../../../../generated/GraphqlResolverTypes.js"
import { User } from "../../../Data/Identity/User.js"
import { runsService } from "../../../Services/Runs/index.js"
import { RpcError } from "../../../Utils/RpcError.js"
import { memberOnly, ownData, RootFieldAuthorization } from "../../GraphqlAuthorization.js"
import { GraphqlRequestContext } from "../../GraphqlServer.js"

// Layer 1 (the gate): who may call each root field. Layer 2 (whose runs a
// caller may see: their own and their mutual-follow friends') is RunsService.
export const runsAuthorization: RootFieldAuthorization = {
    Query: {
        runFeed: ownData(),
        run: memberOnly("runsService.getRunForViewer: the runner or one of their friends"),
        runnerFollowing: ownData(),
    },
    Mutation: {
        createRun: ownData(),
        deleteRun: memberOnly("runsService.deleteRun: the runner"),
        followRunner: ownData(),
        unfollowRunner: ownData(),
    },
}

function requireUserId(context: GraphqlRequestContext): string {
    const userId = context.principal?.userId
    if (userId === undefined) {
        throw new RpcError("UNAUTHENTICATED", "Runs require a signed-in runner.")
    }
    return userId
}

/** A friend-safe name: the display name, never an email address. */
export function runnerDisplayName(user: User): string {
    const name = user.displayName.trim()
    if (!name.includes("@")) {
        return name
    }
    const local = name.split("@")[0] ?? "Runner"
    return local.charAt(0).toUpperCase() + local.slice(1)
}

export const runsResolvers: GqlResolvers = {
    Query: {
        runFeed: async (_parent, { input }, context) => {
            return await runsService.listFeed({
                requestingUserId: requireUserId(context),
                connection: input.connection,
            })
        },
        run: async (_parent, { id }, context) => {
            return await runsService.getRunForViewer({ requestingUserId: requireUserId(context), runId: id })
        },
        runnerFollowing: async (_parent, _args, context) => {
            const following = await runsService.listFollowing(requireUserId(context))
            return await Promise.all(
                following.map(async (entry) => ({
                    userId: entry.userId,
                    isFriend: entry.isFriend,
                    name: runnerDisplayName(await context.userDataloader.load(entry.userId)),
                })),
            )
        },
    },

    Mutation: {
        createRun: async (_parent, { input }, context) => {
            return await runsService.createRun({
                requestingUserId: requireUserId(context),
                idempotencyKey: input.idempotencyKey,
                fields: { ...input.fields, startedAt: new Date(input.fields.startedAt) },
            })
        },
        deleteRun: async (_parent, { input }, context) => {
            await runsService.deleteRun({ requestingUserId: requireUserId(context), runId: input.objectId })
            return true
        },
        followRunner: async (_parent, { input }, context) => {
            const requestingUserId = requireUserId(context)
            const userId = await runsService.followRunner({ requestingUserId, email: input.email })
            const following = await runsService.listFollowing(requestingUserId)
            return {
                userId,
                isFriend: following.some((entry) => entry.userId === userId && entry.isFriend),
                name: runnerDisplayName(await context.userDataloader.load(userId)),
            }
        },
        unfollowRunner: async (_parent, { input }, context) => {
            await runsService.unfollowRunner({
                requestingUserId: requireUserId(context),
                userId: input.userId,
            })
            return true
        },
    },

    Run: {
        paceSecondsPerKm: (run) =>
            run.distanceMeters >= 10 ? run.durationSeconds / (run.distanceMeters / 1000) : undefined,
        route: (run) =>
            run.route.map(([latitude, longitude, secondsFromStart]) => ({
                latitude,
                longitude,
                secondsFromStart,
            })),
        splits: (run) => run.splits,
        runnerName: async (run, _args, context) =>
            runnerDisplayName(await context.userDataloader.load(run.runnerUserId)),
        isMine: (run, _args, context) => run.runnerUserId === context.principal?.userId,
        createdTime: (run) => run.rowCreatedAt,
    },
}
