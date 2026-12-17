-- Socle phase 1 : comptes, sessions, audit, communes du pilote.
-- Les entités marketplace (boutique, produit, opportunité, paiement, publicité)
-- seront ajoutées dans les migrations des phases suivantes.

CREATE TABLE users (
    id UUID PRIMARY KEY,
    phone VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(180) UNIQUE,
    password_hash VARCHAR(100) NOT NULL,
    first_name VARCHAR(80) NOT NULL,
    last_name VARCHAR(80) NOT NULL,
    role VARCHAR(32) NOT NULL,
    status VARCHAR(32) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    CONSTRAINT users_role_chk CHECK (role IN (
        'ARTISAN', 'MASTER_ARTISAN', 'APPRENTICE', 'CLIENT', 'ORGANIZATION', 'ADMIN'
    )),
    CONSTRAINT users_status_chk CHECK (status IN (
        'PENDING_VALIDATION', 'ACTIVE', 'SUSPENDED', 'REJECTED'
    ))
);

CREATE INDEX users_role_idx ON users (role);
CREATE INDEX users_status_idx ON users (status);

CREATE TABLE refresh_tokens (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    token_hash VARCHAR(64) NOT NULL UNIQUE,
    expires_at TIMESTAMPTZ NOT NULL,
    revoked_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL
);

CREATE INDEX refresh_tokens_user_idx ON refresh_tokens (user_id);

CREATE TABLE audit_logs (
    id UUID PRIMARY KEY,
    actor_id UUID REFERENCES users (id) ON DELETE SET NULL,
    action VARCHAR(80) NOT NULL,
    target_type VARCHAR(80),
    target_id UUID,
    details VARCHAR(500),
    created_at TIMESTAMPTZ NOT NULL
);

CREATE INDEX audit_logs_created_idx ON audit_logs (created_at);

CREATE TABLE communes (
    id UUID PRIMARY KEY,
    name VARCHAR(120) NOT NULL UNIQUE,
    zone VARCHAR(32) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE
);

-- Pilote Lacs 1. La liste officielle des communes reste à confirmer.
INSERT INTO communes (id, name, zone, active) VALUES
    ('11111111-1111-4111-8111-111111111111', 'Aného', 'LACS_1', TRUE),
    ('22222222-2222-4222-8222-222222222222', 'Glidji', 'LACS_1', TRUE);
