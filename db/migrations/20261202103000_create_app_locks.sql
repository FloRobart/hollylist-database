-- ============================================
-- Migration: 20261202103000_create_app_locks
-- Description: The code that locks the application, shared by every device of a user.
-- Author: Floris Robart
-- ============================================



-- migrate:up

-- One row per user who has chosen a code. Only the hash of the code is stored.
-- A code of 4 digits is quickly guessed by trying them all: the API counts the failed attempts,
-- and refuses the next ones until blocked_until.
CREATE TABLE app_locks (
    user_id INTEGER PRIMARY KEY,
    code_hash VARCHAR(255) NOT NULL,
    failed_attempts INTEGER NOT NULL DEFAULT 0,
    blocked_until TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT check_app_locks_failed_attempts_not_negative CHECK (failed_attempts >= 0)
);

-- Keep updated_at up to date
CREATE TRIGGER update_app_locks_updated_at
BEFORE UPDATE ON app_locks
FOR EACH ROW
EXECUTE FUNCTION update_updated_at();



-- migrate:down

DROP TABLE IF EXISTS app_locks;
