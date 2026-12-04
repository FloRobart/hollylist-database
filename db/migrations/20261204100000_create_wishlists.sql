-- ============================================
-- Migration: 20261204100000_create_wishlists
-- Description: The wishlist of each user, the secret link that shares it with its relatives,
--              and the wishes these relatives reserve, hidden from the user.
-- Author: Floris Robart
-- ============================================



-- migrate:up

-- ------------------------------------------
-- Table: wishes
-- ------------------------------------------

-- What a user would like to be given: its own wishlist, which it can share with its relatives
CREATE TABLE wishes (
    id INTEGER PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    wish_name VARCHAR(255) NOT NULL,
    wish_description TEXT,
    price NUMERIC(12, 2) NOT NULL DEFAULT 0,
    link VARCHAR(2048),

    user_id INTEGER NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT check_wishes_price_not_negative CHECK (price >= 0),

    -- Target of the foreign key of wish_reservations, which checks that a reservation and its wish
    -- belong to the same user
    CONSTRAINT wishes_id_user_id_key UNIQUE (id, user_id)
);

-- Every request of the API only reads the rows of one user
CREATE INDEX wishes_user_id_idx ON wishes (user_id);



-- ------------------------------------------
-- Table: wishlist_shares
-- ------------------------------------------

-- The secret link with which a user shares its wishlist: at most one per user.
-- Anyone who knows the token can read the wishlist without being logged in. A new token makes the
-- former link useless. The token is kept as it is, not as a hash: the user must be able to copy
-- its link again.
CREATE TABLE wishlist_shares (
    user_id INTEGER PRIMARY KEY,
    share_token VARCHAR(64) NOT NULL,

    -- The name shown to the relatives. The authentication server, which knows the pseudo of the user,
    -- cannot be asked without the session of the user: the pseudo is copied when the link is created
    owner_name VARCHAR(255) NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Also the index used to find a wishlist from its link
    CONSTRAINT wishlist_shares_share_token_key UNIQUE (share_token)
);



-- ------------------------------------------
-- Table: wish_reservations
-- ------------------------------------------

-- The wishes a relative has reserved from the shared link, so that two relatives do not give the
-- same gift. Kept apart from wishes: the requests of the owner of the wishlist never read this
-- table, which keeps the surprise.
-- Only the hash of the key of the reservation is stored: the relative who reserved can cancel,
-- no one else.
CREATE TABLE wish_reservations (
    wish_id INTEGER PRIMARY KEY,
    reserved_by VARCHAR(100),
    reservation_key_hash VARCHAR(64) NOT NULL,

    user_id INTEGER NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- A reservation can only be made on a wish of the same user, and disappears with its wish
    CONSTRAINT wish_reservations_wish_id_user_id_fkey FOREIGN KEY (wish_id, user_id)
        REFERENCES wishes (id, user_id) ON DELETE CASCADE
);



-- ------------------------------------------
-- Triggers: keep updated_at up to date
-- ------------------------------------------

CREATE TRIGGER update_wishes_updated_at
BEFORE UPDATE ON wishes
FOR EACH ROW
EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_wishlist_shares_updated_at
BEFORE UPDATE ON wishlist_shares
FOR EACH ROW
EXECUTE FUNCTION update_updated_at();



-- migrate:down

-- Dropping a table also drops its triggers and its indexes
DROP TABLE IF EXISTS wish_reservations;
DROP TABLE IF EXISTS wishlist_shares;
DROP TABLE IF EXISTS wishes;
