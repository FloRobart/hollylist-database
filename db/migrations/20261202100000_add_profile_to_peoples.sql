-- ============================================
-- Migration: 20261202100000_add_profile_to_peoples
-- Description: What helps to find the right gift for a person: a description,
--              what it likes, what it does not like, and a birthday without its year.
-- Author: Floris Robart
-- ============================================



-- migrate:up

ALTER TABLE peoples
    -- A birthday is often known without its year: the day and the month of date_of_birth are then
    -- right, but its year means nothing
    ADD COLUMN is_birth_year_known BOOLEAN NOT NULL DEFAULT TRUE,

    ADD COLUMN people_description TEXT,
    ADD COLUMN interests TEXT[] NOT NULL DEFAULT '{}',
    ADD COLUMN dislikes TEXT[] NOT NULL DEFAULT '{}';



-- migrate:down

ALTER TABLE peoples
    DROP COLUMN dislikes,
    DROP COLUMN interests,
    DROP COLUMN people_description,
    DROP COLUMN is_birth_year_known;
