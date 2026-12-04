\restrict dbmate

-- Dumped from database version 18.6 (Debian 18.6-1.pgdg13+2)
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: update_updated_at(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: app_locks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.app_locks (
    user_id integer NOT NULL,
    code_hash character varying(255) NOT NULL,
    failed_attempts integer DEFAULT 0 NOT NULL,
    blocked_until timestamp with time zone,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT check_app_locks_failed_attempts_not_negative CHECK ((failed_attempts >= 0))
);


--
-- Name: event_peoples; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.event_peoples (
    event_id integer NOT NULL,
    people_id integer NOT NULL,
    user_id integer NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.events (
    id integer NOT NULL,
    event_type character varying(50) NOT NULL,
    event_name character varying(255),
    event_description text,
    event_date date,
    is_yearly boolean DEFAULT false NOT NULL,
    user_id integer NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.events ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: gifts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.gifts (
    id integer NOT NULL,
    gift_name character varying(255) NOT NULL,
    gift_description text,
    gift_year integer,
    price numeric(12,2) DEFAULT 0 NOT NULL,
    link character varying(2048),
    people_id integer NOT NULL,
    user_id integer NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    event_id integer,
    is_purchased boolean DEFAULT false NOT NULL,
    purchase_date date,
    CONSTRAINT check_gifts_price_not_negative CHECK ((price >= (0)::numeric))
);


--
-- Name: gifts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.gifts ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.gifts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: peoples; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.peoples (
    id integer NOT NULL,
    first_name character varying(255) NOT NULL,
    last_name character varying(255) DEFAULT NULL::character varying,
    date_of_birth date,
    user_id integer NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    is_birth_year_known boolean DEFAULT true NOT NULL,
    people_description text,
    interests text[] DEFAULT '{}'::text[] NOT NULL,
    dislikes text[] DEFAULT '{}'::text[] NOT NULL
);


--
-- Name: peoples_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.peoples ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.peoples_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: push_subscriptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.push_subscriptions (
    id integer NOT NULL,
    endpoint character varying(2048) NOT NULL,
    p256dh_key character varying(255) NOT NULL,
    auth_key character varying(255) NOT NULL,
    user_id integer NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: push_subscriptions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.push_subscriptions ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.push_subscriptions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: schema_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.schema_migrations (
    version character varying NOT NULL
);


--
-- Name: sent_reminders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sent_reminders (
    event_id integer NOT NULL,
    occurrence_date date NOT NULL,
    reminder_date date NOT NULL,
    user_id integer NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: app_locks app_locks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_locks
    ADD CONSTRAINT app_locks_pkey PRIMARY KEY (user_id);


--
-- Name: event_peoples event_peoples_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_peoples
    ADD CONSTRAINT event_peoples_pkey PRIMARY KEY (event_id, people_id);


--
-- Name: events events_id_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.events
    ADD CONSTRAINT events_id_user_id_key UNIQUE (id, user_id);


--
-- Name: events events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.events
    ADD CONSTRAINT events_pkey PRIMARY KEY (id);


--
-- Name: gifts gifts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gifts
    ADD CONSTRAINT gifts_pkey PRIMARY KEY (id);


--
-- Name: peoples peoples_id_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.peoples
    ADD CONSTRAINT peoples_id_user_id_key UNIQUE (id, user_id);


--
-- Name: peoples peoples_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.peoples
    ADD CONSTRAINT peoples_pkey PRIMARY KEY (id);


--
-- Name: push_subscriptions push_subscriptions_endpoint_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.push_subscriptions
    ADD CONSTRAINT push_subscriptions_endpoint_key UNIQUE (endpoint);


--
-- Name: push_subscriptions push_subscriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.push_subscriptions
    ADD CONSTRAINT push_subscriptions_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: sent_reminders sent_reminders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sent_reminders
    ADD CONSTRAINT sent_reminders_pkey PRIMARY KEY (event_id, occurrence_date, reminder_date);


--
-- Name: event_peoples_people_id_user_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX event_peoples_people_id_user_id_idx ON public.event_peoples USING btree (people_id, user_id);


--
-- Name: events_calendar_type_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX events_calendar_type_key ON public.events USING btree (user_id, event_type) WHERE ((event_type)::text = ANY ((ARRAY['birthday'::character varying, 'christmas'::character varying, 'valentines_day'::character varying, 'easter'::character varying, 'grandmothers_day'::character varying, 'mothers_day'::character varying, 'fathers_day'::character varying, 'grandfathers_day'::character varying])::text[]));


--
-- Name: events_user_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX events_user_id_idx ON public.events USING btree (user_id);


--
-- Name: gifts_event_id_user_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX gifts_event_id_user_id_idx ON public.gifts USING btree (event_id, user_id);


--
-- Name: gifts_user_id_people_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX gifts_user_id_people_id_idx ON public.gifts USING btree (user_id, people_id);


--
-- Name: peoples_user_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX peoples_user_id_idx ON public.peoples USING btree (user_id);


--
-- Name: push_subscriptions_user_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX push_subscriptions_user_id_idx ON public.push_subscriptions USING btree (user_id);


--
-- Name: app_locks update_app_locks_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_app_locks_updated_at BEFORE UPDATE ON public.app_locks FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();


--
-- Name: events update_events_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_events_updated_at BEFORE UPDATE ON public.events FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();


--
-- Name: gifts update_gifts_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_gifts_updated_at BEFORE UPDATE ON public.gifts FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();


--
-- Name: peoples update_peoples_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_peoples_updated_at BEFORE UPDATE ON public.peoples FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();


--
-- Name: push_subscriptions update_push_subscriptions_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_push_subscriptions_updated_at BEFORE UPDATE ON public.push_subscriptions FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();


--
-- Name: event_peoples event_peoples_event_id_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_peoples
    ADD CONSTRAINT event_peoples_event_id_user_id_fkey FOREIGN KEY (event_id, user_id) REFERENCES public.events(id, user_id) ON DELETE CASCADE;


--
-- Name: event_peoples event_peoples_people_id_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_peoples
    ADD CONSTRAINT event_peoples_people_id_user_id_fkey FOREIGN KEY (people_id, user_id) REFERENCES public.peoples(id, user_id) ON DELETE CASCADE;


--
-- Name: gifts gifts_event_id_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gifts
    ADD CONSTRAINT gifts_event_id_user_id_fkey FOREIGN KEY (event_id, user_id) REFERENCES public.events(id, user_id) ON DELETE SET NULL (event_id);


--
-- Name: gifts gifts_people_id_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gifts
    ADD CONSTRAINT gifts_people_id_user_id_fkey FOREIGN KEY (people_id, user_id) REFERENCES public.peoples(id, user_id) ON DELETE CASCADE;


--
-- Name: sent_reminders sent_reminders_event_id_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sent_reminders
    ADD CONSTRAINT sent_reminders_event_id_user_id_fkey FOREIGN KEY (event_id, user_id) REFERENCES public.events(id, user_id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict dbmate


--
-- Dbmate schema migrations
--

INSERT INTO public.schema_migrations (version) VALUES
    ('20261108120000'),
    ('20261202100000'),
    ('20261202101000'),
    ('20261202102000'),
    ('20261202103000'),
    ('20261202104000');
