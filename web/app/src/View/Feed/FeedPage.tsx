import { Button, EmptyState, Input, Skeleton, useToast } from "@ui"
import React, { useEffect, useState } from "react"
import {
    useFollowRunnerMutation,
    useRunFeedQuery,
    useRunnerFollowingQuery,
    type RunFieldsFragment,
} from "../../generated/graphql/types"
import * as styles from "./FeedPage.styles.css"
import { formatDuration, formatKm, formatPace, formatWhen, routePath } from "./RunFormat"

const FEED_INPUT = {
    connection: { pagination: { first: 30 }, sort: [{ fieldName: "startedAt", direction: "desc" as const }] },
}

/** The Stride feed: the signed-in runner's runs and their friends' runs. */
export default function FeedPage(): React.ReactElement {
    const feed = useRunFeedQuery({ variables: { input: FEED_INPUT }, fetchPolicy: "cache-and-network" })
    const following = useRunnerFollowingQuery()

    // The phone saves runs; keep the web feed current without a reload.
    useEffect(() => {
        const timer = window.setInterval(() => void feed.refetch(), 5000)
        return () => window.clearInterval(timer)
    }, [feed])

    const runs = (feed.data?.runFeed.nodes ?? []).flatMap((run) => (run ? [run] : []))

    return (
        <section className={styles.page}>
            <header className={styles.header}>
                <div>
                    <h1 className={styles.title}>Feed</h1>
                    <p className={styles.subtitle}>Your runs and your friends' runs.</p>
                </div>
            </header>
            <div className={styles.layout}>
                <div className={styles.feed}>
                    {feed.loading && !feed.data ? (
                        <>
                            <Skeleton height={180} />
                            <Skeleton height={180} />
                        </>
                    ) : feed.error && !feed.data ? (
                        <EmptyState title="The feed did not load" description={feed.error.message} />
                    ) : runs.length === 0 ? (
                        <EmptyState
                            title="No runs yet"
                            description="Record a run in the Stride app, or follow a friend to see theirs."
                        />
                    ) : (
                        runs.map((run) => <RunCard key={run.id} run={run} />)
                    )}
                </div>
                <div className={styles.side}>
                    <FollowBox onFollowed={() => void Promise.all([following.refetch(), feed.refetch()])} />
                    <div className={styles.widget}>
                        <h2 className={styles.widgetTitle}>Friends</h2>
                        {(following.data?.runnerFollowing ?? []).length === 0 ? (
                            <p className={styles.muted}>Nobody yet.</p>
                        ) : (
                            <ul className={styles.friendList}>
                                {following.data?.runnerFollowing.map((person) => (
                                    <li key={person.userId} className={styles.friend}>
                                        <span className={styles.avatar}>{person.name.charAt(0)}</span>
                                        <span>{person.name}</span>
                                        <span className={styles.muted}>
                                            {person.isFriend ? "Friend" : "Asked"}
                                        </span>
                                    </li>
                                ))}
                            </ul>
                        )}
                    </div>
                </div>
            </div>
        </section>
    )
}

function RunCard({ run }: { run: RunFieldsFragment }): React.ReactElement {
    const path = routePath(run.route, 320, 180)
    const fastest = run.splits.length > 0 ? Math.min(...run.splits.map((split) => split.seconds)) : null
    return (
        <article className={styles.runCard} data-run-id={run.id}>
            <svg
                className={styles.map}
                viewBox="0 0 320 180"
                preserveAspectRatio="xMidYMid meet"
                role="img"
                aria-label={`Route of ${run.title}`}
            >
                <path d={path} className={styles.routeCasing} />
                <path d={path} className={styles.route} />
            </svg>
            <div className={styles.runBody}>
                <div className={styles.runHead}>
                    <span className={styles.avatar}>{run.runnerName.charAt(0)}</span>
                    <div>
                        <div className={styles.runner}>{run.isMine ? "You" : run.runnerName}</div>
                        <div className={styles.muted}>{formatWhen(run.startedAt)}</div>
                    </div>
                </div>
                <h3 className={styles.runTitle}>{run.title}</h3>
                <dl className={styles.stats}>
                    <div>
                        <dt>Distance</dt>
                        <dd>{formatKm(run.distanceMeters)}</dd>
                    </div>
                    <div>
                        <dt>Time</dt>
                        <dd>{formatDuration(run.durationSeconds)}</dd>
                    </div>
                    <div>
                        <dt>Pace</dt>
                        <dd>{formatPace(run.paceSecondsPerKm)}</dd>
                    </div>
                </dl>
                {run.splits.length > 0 ? (
                    <ol className={styles.splits}>
                        {run.splits.map((split) => (
                            <li
                                key={split.kilometre}
                                className={split.seconds === fastest ? styles.fastSplit : undefined}
                            >
                                <span>km {split.kilometre}</span>
                                <span>{formatPace(split.seconds)}</span>
                            </li>
                        ))}
                    </ol>
                ) : null}
            </div>
        </article>
    )
}

function FollowBox({ onFollowed }: { onFollowed: () => void }): React.ReactElement {
    const [email, setEmail] = useState("")
    const [follow, state] = useFollowRunnerMutation()
    const toast = useToast()
    const submit = async (event: React.FormEvent): Promise<void> => {
        event.preventDefault()
        try {
            const result = await follow({ variables: { input: { email } } })
            const person = result.data?.followRunner
            toast.publish({
                title: person?.isFriend
                    ? `You and ${person.name} are friends`
                    : `Following ${person?.name ?? "runner"}`,
                tone: "success",
            })
            setEmail("")
            onFollowed()
        } catch (caught) {
            toast.publish({
                title: caught instanceof Error ? caught.message : "Could not follow.",
                tone: "danger",
            })
        }
    }
    return (
        <form className={styles.widget} onSubmit={(event) => void submit(event)}>
            <h2 className={styles.widgetTitle}>Add a friend</h2>
            <p className={styles.muted}>
                Follow them by email. You see each other's runs once they follow you back.
            </p>
            <Input
                type="email"
                value={email}
                placeholder="friend@example.com"
                onChange={(event) => setEmail(event.target.value)}
            />
            <Button type="submit" disabled={state.loading || email.trim().length === 0}>
                Follow
            </Button>
        </form>
    )
}
