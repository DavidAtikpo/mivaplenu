-- Publications affichées sur la page d'accueil.

CREATE TABLE job_posts (
    id UUID PRIMARY KEY,
    title VARCHAR(160) NOT NULL,
    kind VARCHAR(32) NOT NULL,
    description VARCHAR(2000) NOT NULL,
    place VARCHAR(160),
    published_at TIMESTAMPTZ NOT NULL,
    CONSTRAINT job_posts_kind_chk CHECK (kind IN ('EMPLOI', 'STAGE', 'APPRENTISSAGE'))
);

CREATE INDEX job_posts_published_idx ON job_posts (published_at DESC);

CREATE TABLE news_items (
    id UUID PRIMARY KEY,
    title VARCHAR(160) NOT NULL,
    summary VARCHAR(500) NOT NULL,
    published_at TIMESTAMPTZ NOT NULL
);

CREATE INDEX news_items_published_idx ON news_items (published_at DESC);

CREATE TABLE community_events (
    id UUID PRIMARY KEY,
    title VARCHAR(160) NOT NULL,
    description VARCHAR(2000) NOT NULL,
    place VARCHAR(160) NOT NULL,
    starts_at TIMESTAMPTZ NOT NULL,
    published_at TIMESTAMPTZ NOT NULL
);

CREATE INDEX community_events_starts_idx ON community_events (starts_at);
