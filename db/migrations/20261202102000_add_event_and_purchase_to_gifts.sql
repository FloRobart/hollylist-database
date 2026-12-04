-- ============================================
-- Migration: 20261202102000_add_event_and_purchase_to_gifts
-- Description: The event a gift is given for, and its purchase.
-- Author: Floris Robart
-- ============================================



-- migrate:up

ALTER TABLE gifts
    -- A gift without event nor year is only an idea
    ADD COLUMN event_id INTEGER,

    -- The date of a purchase can be planned before it is done, and can be forgotten afterwards:
    -- whether the gift is purchased does not depend on it
    ADD COLUMN is_purchased BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN purchase_date DATE,

    -- A gift can only be given for an event of the same user. It outlives the deletion of its event
    ADD CONSTRAINT gifts_event_id_user_id_fkey FOREIGN KEY (event_id, user_id)
        REFERENCES events (id, user_id) ON DELETE SET NULL (event_id);

-- Serves the foreign key, which looks for the gifts of a deleted event
CREATE INDEX gifts_event_id_user_id_idx ON gifts (event_id, user_id);

-- Until now, every gift with a year was a Christmas gift
UPDATE gifts
SET event_id = events.id
FROM events
WHERE events.user_id = gifts.user_id
    AND events.event_type = 'christmas'
    AND gifts.gift_year IS NOT NULL;

-- The Christmas of the former years are over: their gifts have been purchased, on a date nobody wrote down
UPDATE gifts
SET is_purchased = TRUE
WHERE gift_year < EXTRACT(YEAR FROM CURRENT_DATE);



-- migrate:down

-- Dropping a column also drops its indexes and its constraints
ALTER TABLE gifts
    DROP COLUMN purchase_date,
    DROP COLUMN is_purchased,
    DROP COLUMN event_id;
