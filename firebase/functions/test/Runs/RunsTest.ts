import { expect } from "chai"
import { GqlRun, GqlRunConnection, GqlRunnerFollowing } from "../../generated/GraphqlResolverTypes.js"
import { buildCreateUserFields, buildCreateUserInput } from "../Utils/Factories/UserFactory.js"
import { newIdempotencyKey } from "../Utils/Factories/RandomValues.js"
import { asUser, executeGql, executeGqlAt, firstGqlError } from "../Utils/Gql/GqlUtils.js"
import { addDefaults } from "../Utils/TestContext.js"

const createRunMutation = `mutation CreateRun($input: CreateRunInput!) {
    createRun(input: $input) { id title distanceMeters paceSecondsPerKm isMine route { latitude } splits { kilometre seconds } }
}`
const feedQuery = `query Feed($input: RunFeedInput!) { runFeed(input: $input) { nodes { id isMine runnerName } } }`
const followMutation = `mutation Follow($input: FollowRunnerInput!) { followRunner(input: $input) { userId isFriend name } }`
const feedInput = {
    input: {
        connection: { pagination: { first: 10 }, sort: [{ fieldName: "startedAt", direction: "desc" }] },
    },
}

function runFields(title: string) {
    return {
        title,
        startedAt: "2026-12-11T07:00:00Z",
        durationSeconds: 600,
        distanceMeters: 2000,
        route: [
            { latitude: 32.08, longitude: -81.09, secondsFromStart: 0 },
            { latitude: 32.098, longitude: -81.09, secondsFromStart: 600 },
        ],
        splits: [
            { kilometre: 1, seconds: 290 },
            { kilometre: 2, seconds: 310 },
        ],
    }
}

describe("Runs", function () {
    it("shows a runner their own runs and their friends' runs, never a one-way follower's", async function () {
        await addDefaults(this, ["account", "user"])
        const me = this.defaults.user!
        const accountId = this.defaults.account!.id
        const friend = await this.identityHelper.createAndGetUser(
            buildCreateUserInput({ fields: buildCreateUserFields({ accountId }) }),
        )
        const stranger = await this.identityHelper.createAndGetUser(
            buildCreateUserInput({ fields: buildCreateUserFields({ accountId }) }),
        )

        const mine = await executeGqlAt<GqlRun>(
            this.apolloServer,
            createRunMutation,
            { input: { idempotencyKey: newIdempotencyKey(), fields: runFields("Mine") } },
            "createRun",
            asUser(me),
        )
        expect(mine.id).to.match(/^run_/)
        expect(mine.isMine).to.equal(true)
        expect(mine.paceSecondsPerKm).to.equal(300)
        expect(mine.splits).to.have.length(2)

        const friendsRun = await executeGqlAt<GqlRun>(
            this.apolloServer,
            createRunMutation,
            { input: { idempotencyKey: newIdempotencyKey(), fields: runFields("Friend's") } },
            "createRun",
            asUser(friend),
        )

        // A one-way follow is not friendship: the stranger follows me, I do not follow back.
        await executeGqlAt<GqlRunnerFollowing>(
            this.apolloServer,
            followMutation,
            { input: { email: me.email } },
            "followRunner",
            asUser(stranger),
        )
        const strangerFeed = await executeGqlAt<GqlRunConnection>(
            this.apolloServer,
            feedQuery,
            feedInput,
            "runFeed",
            asUser(stranger),
        )
        expect(strangerFeed.nodes).to.have.length(0)
        const refused = await executeGql(
            this.apolloServer,
            `query { run(id: "${mine.id}") { id } }`,
            {},
            asUser(stranger),
        )
        expect(firstGqlError(refused).code).to.equal("NOT_FOUND")

        // Mutual follow: friends.
        const first = await executeGqlAt<GqlRunnerFollowing>(
            this.apolloServer,
            followMutation,
            { input: { email: friend.email } },
            "followRunner",
            asUser(me),
        )
        expect(first.isFriend).to.equal(false)
        const back = await executeGqlAt<GqlRunnerFollowing>(
            this.apolloServer,
            followMutation,
            { input: { email: me.email } },
            "followRunner",
            asUser(friend),
        )
        expect(back.isFriend).to.equal(true)

        const feed = await executeGqlAt<GqlRunConnection>(
            this.apolloServer,
            feedQuery,
            feedInput,
            "runFeed",
            asUser(me),
        )
        expect(feed.nodes.map((run) => run?.id).sort()).to.deep.equal([mine.id, friendsRun.id].sort())
        expect(feed.nodes.every((run) => !run?.runnerName.includes("@"))).to.equal(true)

        const notYours = await executeGql(
            this.apolloServer,
            `mutation { deleteRun(input: { objectId: "${friendsRun.id}" }) }`,
            {},
            asUser(me),
        )
        expect(firstGqlError(notYours).code).to.equal("PERMISSION_DENIED")
    })
})
