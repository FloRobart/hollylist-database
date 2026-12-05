-- ============================================
-- Migration: 20261205100000_add_occasion_wishlists
-- Description: Several wishlists per user, each for an occasion (Christmas 2026, a housewarming...)
--              or for the whole year, each with its own secret link.
-- Author: Floris Robart
-- ============================================



-- migrate:up

-- ------------------------------------------
-- Table: wishlists
-- ------------------------------------------

-- The wishlists of a user. A wishlist is for an occasion of a year (its type uses the types of the
-- events: christmas, birthday, housewarming...), or for the whole year when it has no occasion.
-- It is not an event of the events table: those are the events of the relatives of the user.
-- The API computes the date of the occasions of the calendar (Christmas, Easter...): occasion_date
-- only holds the date chosen by the user for the other ones, and stays empty when it is not known.
CREATE TABLE wishlists (
    id INTEGER PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    wishlist_name VARCHAR(255),
    occasion_type VARCHAR(50),
    occasion_year SMALLINT,
    occasion_date DATE,

    user_id INTEGER NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- An occasion always has its year, and a wishlist for the whole year has neither
    CONSTRAINT check_wishlists_occasion_year CHECK ((occasion_type IS NULL) = (occasion_year IS NULL)),

    -- The date of the occasion is in its year
    CONSTRAINT check_wishlists_occasion_date CHECK (
        occasion_date IS NULL OR EXTRACT(YEAR FROM occasion_date) = occasion_year
    ),

    -- Target of the foreign keys which check that a wish, or a link, and its wishlist belong to the same user
    CONSTRAINT wishlists_id_user_id_key UNIQUE (id, user_id)
);

-- Every request of the API only reads the rows of one user
CREATE INDEX wishlists_user_id_idx ON wishlists (user_id);

CREATE TRIGGER update_wishlists_updated_at
BEFORE UPDATE ON wishlists
FOR EACH ROW
EXECUTE FUNCTION update_updated_at();



-- ------------------------------------------
-- Data: the wishlist of the current users
-- ------------------------------------------

-- Until now, a user had a single wishlist: it becomes its wishlist for the whole year
INSERT INTO wishlists (user_id)
SELECT user_id FROM wishes
UNION
SELECT user_id FROM wishlist_shares;



-- ------------------------------------------
-- Table: wishes
-- ------------------------------------------

ALTER TABLE wishes ADD COLUMN wishlist_id INTEGER;

-- Each user has a single wishlist at this point
UPDATE wishes
SET wishlist_id = wishlists.id
FROM wishlists
WHERE wishlists.user_id = wishes.user_id;

ALTER TABLE wishes
    ALTER COLUMN wishlist_id SET NOT NULL,

    -- A wish is in a wishlist of the same user, and disappears with it
    ADD CONSTRAINT wishes_wishlist_id_user_id_fkey FOREIGN KEY (wishlist_id, user_id)
        REFERENCES wishlists (id, user_id) ON DELETE CASCADE;

-- Reads the wishes of a wishlist, and serves the foreign key
CREATE INDEX wishes_wishlist_id_user_id_idx ON wishes (wishlist_id, user_id);



-- ------------------------------------------
-- Table: wishlist_shares
-- ------------------------------------------

-- The secret link now shares one wishlist, not every wish of the user: at most one link per wishlist
ALTER TABLE wishlist_shares ADD COLUMN wishlist_id INTEGER;

UPDATE wishlist_shares
SET wishlist_id = wishlists.id
FROM wishlists
WHERE wishlists.user_id = wishlist_shares.user_id;

-- The links already sent keep working: their token does not change
ALTER TABLE wishlist_shares
    DROP CONSTRAINT wishlist_shares_pkey,
    ALTER COLUMN wishlist_id SET NOT NULL,
    ADD CONSTRAINT wishlist_shares_pkey PRIMARY KEY (wishlist_id),

    -- A link shares a wishlist of the same user, and disappears with it
    ADD CONSTRAINT wishlist_shares_wishlist_id_user_id_fkey FOREIGN KEY (wishlist_id, user_id)
        REFERENCES wishlists (id, user_id) ON DELETE CASCADE;

-- Serves the foreign key
CREATE INDEX wishlist_shares_wishlist_id_user_id_idx ON wishlist_shares (wishlist_id, user_id);



-- migrate:down

-- Back to one link per user: the one of its oldest shared wishlist is kept
DELETE FROM wishlist_shares
WHERE wishlist_id NOT IN (
    SELECT DISTINCT ON (user_id) wishlist_id
    FROM wishlist_shares
    ORDER BY user_id, wishlist_id
);

-- Dropping a column also drops its indexes and its constraints
ALTER TABLE wishlist_shares DROP COLUMN wishlist_id;
ALTER TABLE wishlist_shares ADD CONSTRAINT wishlist_shares_pkey PRIMARY KEY (user_id);

-- Back to a single wishlist per user: the wishes of all its wishlists are gathered
ALTER TABLE wishes DROP COLUMN wishlist_id;

-- Dropping a table also drops its triggers and its indexes
DROP TABLE IF EXISTS wishlists;
