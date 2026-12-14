import { gql } from "@apollo/client"

//
// Codegen inputs only (exported to satisfy noUnusedLocals; never import). See Identity.ts.
//

export const _RunFields = gql`
    fragment RunFields on Run {
        id
        title
        startedAt
        durationSeconds
        distanceMeters
        paceSecondsPerKm
        runnerName
        isMine
        route {
            latitude
            longitude
            secondsFromStart
        }
        splits {
            kilometre
            seconds
        }
    }
`

export const _RunFeed = gql`
    query RunFeed($input: RunFeedInput!) {
        runFeed(input: $input) {
            nodes {
                ...RunFields
            }
            pageInfo {
                hasNextPage
                endCursor
            }
        }
    }
`

export const _RunnerFollowing = gql`
    query RunnerFollowing {
        runnerFollowing {
            userId
            name
            isFriend
        }
    }
`

export const _FollowRunner = gql`
    mutation FollowRunner($input: FollowRunnerInput!) {
        followRunner(input: $input) {
            userId
            name
            isFriend
        }
    }
`
