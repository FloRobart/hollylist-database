-- ============================================
-- Migration: 20261207100000_allow_app_locks_without_code
-- Description: The user can choose to open the application without a code.
-- Author: Floris Robart
-- ============================================



-- migrate:up

-- An empty code_hash means that the user chose to open the application without a code, on every
-- device. Without any row, the user has not chosen yet, and the application asks for a code.
ALTER TABLE app_locks ALTER COLUMN code_hash DROP NOT NULL;



-- migrate:down

-- These users have not chosen a code yet again: the application asks them for one.
DELETE FROM app_locks WHERE code_hash IS NULL;

ALTER TABLE app_locks ALTER COLUMN code_hash SET NOT NULL;
