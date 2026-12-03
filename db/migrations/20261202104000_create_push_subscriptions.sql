-- ============================================
-- Migration: 20261202104000_create_push_subscriptions
-- Description: The browsers that receive the reminders of the events,
--              and the reminders already sent to them.
-- Author: Floris Robart
-- ============================================



-- migrate:up

-- ------------------------------------------
-- Table: push_subscriptions
-- ------------------------------------------

-- The browsers on which a user has enabled the reminders (Web Push).
-- The Android application is not here: it plans the notifications by itself.
CREATE TABLE push_subscriptions (
    id INTEGER PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    endpoint VARCHAR(2048) NOT NULL,
    p256dh_key VARCHAR(255) NOT NULL,
    auth_key VARCHAR(255) NOT NULL,

    user_id INTEGER NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- A browser belongs to the last user who enabled the reminders on it
    CONSTRAINT push_subscriptions_endpoint_key UNIQUE (endpoint)
);

-- The reminders of a user are sent to every one of its browsers
CREATE INDEX push_subscriptions_user_id_idx ON push_subscriptions (user_id);

-- Keep updated_at up to date
CREATE TRIGGER update_push_subscriptions_updated_at
BEFORE UPDATE ON push_subscriptions
FOR EACH ROW
EXECUTE FUNCTION update_updated_at();



-- ------------------------------------------
-- Table: sent_reminders
-- ------------------------------------------

-- The reminders already sent: a restart of the API must not send them again
CREATE TABLE sent_reminders (
    event_id INTEGER NOT NULL,
    occurrence_date DATE NOT NULL,
    reminder_date DATE NOT NULL,
    user_id INTEGER NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (event_id, occurrence_date, reminder_date),

    CONSTRAINT sent_reminders_event_id_user_id_fkey FOREIGN KEY (event_id, user_id)
        REFERENCES events (id, user_id) ON DELETE CASCADE
);



-- migrate:down

DROP TABLE IF EXISTS sent_reminders;
DROP TABLE IF EXISTS push_subscriptions;
