import { and, eq, inArray } from "drizzle-orm"
import { Run, RunSplit, runInsertSchema, runsTable, RoutePoint } from "../../Data/Runs/Run.js"
import { runnerFollowsTable } from "../../Data/Runs/RunnerFollow.js"
import { runsDb } from "../../Data/RunsDatabase.js"
import {
    ConnectionParameters,
    getRowByIdOrThrow,
    idempotentInsertAndGet,
    listRows,
    ListRowsResult,
} from "../../Data/Utils/index.js"
import { RpcError } from "../../Utils/RpcError.js"
import { userService } from "../Identity/index.js"

/**
 * Runs belong to the runner who recorded them. A runner sees their own runs
 * and their friends' runs; two runners are friends when each follows the
 * other (so nobody can read a stranger's routes just by following them).
 * Every method takes the calling user's id from the resolver's principal.
 */
class RunsService {
    /** The caller plus everyone who is a mutual follow of the caller. */
    async visibleRunnerIds(requestingUserId: string): Promise<string[]> {
        const friends = await this.listFriendIds(requestingUserId)
        return [requestingUserId, ...friends]
    }

    async listFriendIds(requestingUserId: string): Promise<string[]> {
        const following = await runsDb
            .select({ id: runnerFollowsTable.followeeUserId })
            .from(runnerFollowsTable)
            .where(eq(runnerFollowsTable.followerUserId, requestingUserId))
        if (following.length === 0) {
            return []
        }
        const followingIds = following.map((row) => row.id)
        const followBack = await runsDb
            .select({ id: runnerFollowsTable.followerUserId })
            .from(runnerFollowsTable)
            .where(
                and(
                    eq(runnerFollowsTable.followeeUserId, requestingUserId),
                    inArray(runnerFollowsTable.followerUserId, followingIds),
                ),
            )
        return followBack.map((row) => row.id)
    }

    async listFeed(request: ListFeedRequest): Promise<ListRowsResult<Run>> {
        const runnerIds = await this.visibleRunnerIds(request.requestingUserId)
        return await listRows(runsDb, runsTable, request.connection, {
            filters: [inArray(runsTable.runnerUserId, runnerIds)],
            sortColumnKeys: ["startedAt", "rowCreatedAt", "distanceMeters"],
        })
    }

    async getRunForViewer(request: GetRunRequest): Promise<Run> {
        const run = await getRowByIdOrThrow(runsDb, runsTable, request.runId)
        const visible = await this.visibleRunnerIds(request.requestingUserId)
        if (!visible.includes(run.runnerUserId)) {
            throw new RpcError("NOT_FOUND", "No such run.")
        }
        return run
    }

    async createRun(request: CreateRunRequest): Promise<Run> {
        const fields = request.fields
        const newRun = runInsertSchema.parse({
            runnerUserId: request.requestingUserId,
            title: fields.title?.trim() || defaultTitle(fields.startedAt),
            startedAt: fields.startedAt,
            durationSeconds: Math.round(fields.durationSeconds),
            distanceMeters: fields.distanceMeters,
            route: fields.route.map((point): RoutePoint => [
                point.latitude,
                point.longitude,
                point.secondsFromStart,
            ]),
            splits: fields.splits.map((split): RunSplit => ({
                kilometre: split.kilometre,
                seconds: split.seconds,
            })),
        })
        return await idempotentInsertAndGet(runsDb, runsTable, newRun, request.idempotencyKey)
    }

    async deleteRun(request: GetRunRequest): Promise<void> {
        const run = await getRowByIdOrThrow(runsDb, runsTable, request.runId)
        if (run.runnerUserId !== request.requestingUserId) {
            throw new RpcError("PERMISSION_DENIED", "Only the runner may delete their run.")
        }
        await runsDb.delete(runsTable).where(eq(runsTable.id, request.runId))
    }

    /** Follow a runner by their email address. Returns the followed user's id. */
    async followRunner(request: FollowRunnerRequest): Promise<string> {
        const followee = await userService.getUserByEmail(request.email)
        if (followee === undefined) {
            throw new RpcError("NOT_FOUND", "No Stride runner has that email address yet.")
        }
        if (followee.id === request.requestingUserId) {
            throw new RpcError("INVALID_ARGUMENT", "You cannot follow yourself.")
        }
        await runsDb
            .insert(runnerFollowsTable)
            .values({ followerUserId: request.requestingUserId, followeeUserId: followee.id })
            .onConflictDoNothing()
        return followee.id
    }

    /** Everyone the caller follows, each marked friend when they follow back. */
    async listFollowing(requestingUserId: string): Promise<{ userId: string; isFriend: boolean }[]> {
        const following = await runsDb
            .select({ id: runnerFollowsTable.followeeUserId })
            .from(runnerFollowsTable)
            .where(eq(runnerFollowsTable.followerUserId, requestingUserId))
        const friends = new Set(await this.listFriendIds(requestingUserId))
        return following.map((row) => ({ userId: row.id, isFriend: friends.has(row.id) }))
    }

    async unfollowRunner(request: { requestingUserId: string; userId: string }): Promise<void> {
        await runsDb
            .delete(runnerFollowsTable)
            .where(
                and(
                    eq(runnerFollowsTable.followerUserId, request.requestingUserId),
                    eq(runnerFollowsTable.followeeUserId, request.userId),
                ),
            )
    }
}

function defaultTitle(startedAt: Date): string {
    const hour = startedAt.getUTCHours()
    if (hour < 11) return "Morning run"
    if (hour < 17) return "Afternoon run"
    return "Evening run"
}

export const runsService = new RunsService()

export interface ListFeedRequest {
    requestingUserId: string
    connection: ConnectionParameters
}

export interface GetRunRequest {
    requestingUserId: string
    runId: string
}

export interface CreateRunRequest {
    requestingUserId: string
    idempotencyKey: string
    fields: {
        title?: string | null
        startedAt: Date
        durationSeconds: number
        distanceMeters: number
        route: { latitude: number; longitude: number; secondsFromStart: number }[]
        splits: { kilometre: number; seconds: number }[]
    }
}

export interface FollowRunnerRequest {
    requestingUserId: string
    email: string
}
