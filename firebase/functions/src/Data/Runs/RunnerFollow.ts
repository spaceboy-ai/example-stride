import { sql } from "drizzle-orm"
import { check, index, text, unique } from "drizzle-orm/pg-core"
import { baseTable } from "../BaseTable.js"

/**
 * One runner following another. Two runners who follow each other are
 * friends, and friends see each other's runs in the feed.
 */
export const runnerFollowsTable = baseTable(
    "runner_follows",
    {
        followerUserId: text("follower_user_id").notNull(),
        followeeUserId: text("followee_user_id").notNull(),
    },
    (table) => [
        unique("runner_follows_pair_unique").on(table.followerUserId, table.followeeUserId),
        check("runner_follows_not_self_check", sql`${table.followerUserId} <> ${table.followeeUserId}`),
        index("runner_follows_followee_user_id_idx").on(table.followeeUserId),
    ],
)

export type RunnerFollow = typeof runnerFollowsTable.$inferSelect
