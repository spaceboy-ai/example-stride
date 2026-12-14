import { createDomainDatabase } from "./BaseDatabase.js"
import { idempotencyKeysTable } from "./IdempotencyKeys.js"
import { runnerFollowsTable } from "./Runs/RunnerFollow.js"
import { runsTable } from "./Runs/Run.js"

// The Runs domain's database handle.
export const runsDb = createDomainDatabase({
    runsTable,
    runnerFollowsTable,
    idempotencyKeysTable,
})

export type RunsDatabase = typeof runsDb
