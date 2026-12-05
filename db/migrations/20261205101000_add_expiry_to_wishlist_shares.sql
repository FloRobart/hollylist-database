-- ============================================
-- Migration: 20261205101000_add_expiry_to_wishlist_shares
-- Description: The last day on which the secret link of a wishlist works, if the user chose one.
-- Author: Floris Robart
-- ============================================



-- migrate:up

-- The link works until the end of this day, in the time zone of the API. Empty: it works until the
-- user replaces it or stops sharing. An expired link is kept, so that the user can extend it.
ALTER TABLE wishlist_shares ADD COLUMN expires_on DATE;



-- migrate:down

ALTER TABLE wishlist_shares DROP COLUMN expires_on;
