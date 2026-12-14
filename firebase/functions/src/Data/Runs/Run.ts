import { sql } from "drizzle-orm"
import { check, doublePrecision, index, integer, jsonb, text, timestamp } from "drizzle-orm/pg-core"
import { createInsertSchema } from "drizzle-zod"
import { z } from "zod"
import { baseTable } from "../BaseTable.js"

/** One GPS fix: latitude, longitude, seconds since the run started. */
export type RoutePoint = [number, number, number]

/** One completed kilometre: its number (1-based) and how long it took. */
export interface RunSplit {
    kilometre: number
    seconds: number
}

/** A run recorded by the Stride app, owned by the runner who recorded it. */
export const runsTable = baseTable(
    "runs",
    {
        // A plain id, not a foreign key: users live in the Identity domain.
        runnerUserId: text("runner_user_id").notNull(),
        title: text("title").notNull(),
        startedAt: timestamp("started_at", { withTimezone: true }).notNull(),
        durationSeconds: integer("duration_seconds").notNull(),
        distanceMeters: doublePrecision("distance_meters").notNull(),
        route: jsonb("route").$type<RoutePoint[]>().notNull(),
        splits: jsonb("splits").$type<RunSplit[]>().notNull(),
    },
    (table) => [
        index("runs_runner_user_id_idx").on(table.runnerUserId),
        index("runs_started_at_idx").on(table.startedAt),
        check("runs_duration_check", sql`${table.durationSeconds} >= 0`),
        check("runs_distance_check", sql`${table.distanceMeters} >= 0`),
    ],
)

export type Run = typeof runsTable.$inferSelect
export type NewRun = typeof runsTable.$inferInsert

const routePointSchema = z.tuple([
    z.number().min(-90).max(90),
    z.number().min(-180).max(180),
    z.number().min(0),
])

export const runInsertSchema = createInsertSchema(runsTable, {
    title: (schema) => schema.trim().min(1).max(120),
    durationSeconds: (schema) =>
        schema
            .int()
            .min(0)
            .max(7 * 24 * 3600),
    distanceMeters: (schema) => schema.min(0).max(1_000_000),
    route: () => z.array(routePointSchema).max(20_000),
    splits: () =>
        z.array(z.object({ kilometre: z.number().int().min(1), seconds: z.number().min(0) })).max(1_000),
}).omit({ id: true, rowCreatedAt: true, rowUpdatedAt: true })
