-- Runs domain: GPS runs recorded by the Stride app, and the follow list
-- that makes two runners friends (each follows the other).
-- Matches src/Data/Runs/Run.ts and src/Data/Runs/RunnerFollow.ts exactly.

CREATE TABLE runs (
    id text PRIMARY KEY,
    row_created_at timestamptz NOT NULL DEFAULT now(),
    row_updated_at timestamptz NOT NULL DEFAULT now(),
    runner_user_id text NOT NULL,
    title text NOT NULL,
    started_at timestamptz NOT NULL,
    duration_seconds integer NOT NULL,
    distance_meters double precision NOT NULL,
    route jsonb NOT NULL,
    splits jsonb NOT NULL,
    CONSTRAINT runs_duration_check CHECK (duration_seconds >= 0),
    CONSTRAINT runs_distance_check CHECK (distance_meters >= 0)
);

CREATE INDEX runs_runner_user_id_idx ON runs (runner_user_id);
CREATE INDEX runs_started_at_idx ON runs (started_at);

CREATE TABLE runner_follows (
    id text PRIMARY KEY,
    row_created_at timestamptz NOT NULL DEFAULT now(),
    row_updated_at timestamptz NOT NULL DEFAULT now(),
    follower_user_id text NOT NULL,
    followee_user_id text NOT NULL,
    CONSTRAINT runner_follows_pair_unique UNIQUE (follower_user_id, followee_user_id),
    CONSTRAINT runner_follows_not_self_check CHECK (follower_user_id <> followee_user_id)
);

CREATE INDEX runner_follows_followee_user_id_idx ON runner_follows (followee_user_id);
