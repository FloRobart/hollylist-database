-- ============================================
-- Migration: 20261202101000_create_events
-- Description: The events for which gifts are given (birthdays, Christmas, weddings...),
--              and the people each of them concerns.
-- Author: Floris Robart
-- ============================================



-- migrate:up

-- ------------------------------------------
-- Table: events
-- ------------------------------------------

-- The events of a user. The API knows the types, and computes the date of some of them:
--   - birthday: one event per user, whose date is the one of each person (peoples.date_of_birth);
--   - christmas, mothers_day...: the date comes from the calendar.
-- The other types use event_date, which can be empty: the date is not known yet.
CREATE TABLE events (
    id INTEGER PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    event_type VARCHAR(50) NOT NULL,
    event_name VARCHAR(255),
    event_description TEXT,
    event_date DATE,
    is_yearly BOOLEAN NOT NULL DEFAULT FALSE,

    user_id INTEGER NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Target of foreign keys which check that an event and what is linked to it belong to the same user
    CONSTRAINT events_id_user_id_key UNIQUE (id, user_id)
);

-- Every request of the API only reads the rows of one user
CREATE INDEX events_user_id_idx ON events (user_id);

-- The calendar has a single Christmas: two devices must not create it twice for the same user
CREATE UNIQUE INDEX events_calendar_type_key ON events (user_id, event_type)
WHERE event_type IN (
    'birthday',
    'christmas',
    'valentines_day',
    'easter',
    'grandmothers_day',
    'mothers_day',
    'fathers_day',
    'grandfathers_day'
);



-- ------------------------------------------
-- Table: event_peoples
-- ------------------------------------------

-- The people concerned by each event
CREATE TABLE event_peoples (
    event_id INTEGER NOT NULL,
    people_id INTEGER NOT NULL,
    user_id INTEGER NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (event_id, people_id),

    -- An event only concerns people of the same user, whatever the API sends
    CONSTRAINT event_peoples_event_id_user_id_fkey FOREIGN KEY (event_id, user_id)
        REFERENCES events (id, user_id) ON DELETE CASCADE,
    CONSTRAINT event_peoples_people_id_user_id_fkey FOREIGN KEY (people_id, user_id)
        REFERENCES peoples (id, user_id) ON DELETE CASCADE
);

-- Serves the foreign key, which looks for the events of a deleted person
CREATE INDEX event_peoples_people_id_user_id_idx ON event_peoples (people_id, user_id);



-- ------------------------------------------
-- Trigger: keep updated_at up to date
-- ------------------------------------------

CREATE TRIGGER update_events_updated_at
BEFORE UPDATE ON events
FOR EACH ROW
EXECUTE FUNCTION update_updated_at();



-- ------------------------------------------
-- Data: the events of the current users
-- ------------------------------------------

-- The API creates these two events for a new user: the current ones get them here
INSERT INTO events (event_type, is_yearly, user_id)
SELECT default_events.event_type, TRUE, users.user_id
FROM (SELECT DISTINCT user_id FROM peoples) AS users
CROSS JOIN (VALUES ('birthday'), ('christmas')) AS default_events (event_type);

-- Until now, everyone was given a Christmas gift
INSERT INTO event_peoples (event_id, people_id, user_id)
SELECT events.id, peoples.id, peoples.user_id
FROM peoples
JOIN events ON events.user_id = peoples.user_id;



-- migrate:down

-- Dropping a table also drops its triggers and its indexes
DROP TABLE IF EXISTS event_peoples;
DROP TABLE IF EXISTS events;
