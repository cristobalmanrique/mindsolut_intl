--
-- PostgreSQL database dump
--

\restrict egw8CvUYgKP6bkxGLmKI5M7VCCAqdInVNlk4Y5Fls3R779xluWd8VWvPHUJr7ie

-- Dumped from database version 16.13 (Debian 16.13-1.pgdg12+1)
-- Dumped by pg_dump version 16.13 (Debian 16.13-1.pgdg12+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: vector; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA public;


--
-- Name: EXTENSION vector; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION vector IS 'vector data type and ivfflat and hnsw access methods';


--
-- Name: fn_log_qr_scan(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_log_qr_scan() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE qr_redirects
    SET scan_count = scan_count + 1,
        updated_at = CURRENT_TIMESTAMP
    WHERE id = NEW.entity_id
      AND NEW.event_type = 'qr_scan';
    RETURN NEW;
END;
$$;


--
-- Name: get_similar_resources(integer, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_similar_resources(p_resource_id integer, p_limit integer DEFAULT 6) RETURNS TABLE(resource_id integer, similarity double precision)
    LANGUAGE sql
    AS $$
    SELECT
        re2.resource_id,
        1 - (re1.embedding <=> re2.embedding) AS similarity
    FROM resource_embeddings re1
    JOIN resource_embeddings re2
        ON re1.resource_id <> re2.resource_id
    WHERE re1.resource_id = p_resource_id
      AND re2.embedding IS NOT NULL
    ORDER BY re1.embedding <=> re2.embedding
    LIMIT p_limit;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: behavior_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.behavior_events (
    id bigint NOT NULL,
    user_id integer,
    session_token character varying(100),
    event_type character varying(50) NOT NULL,
    entity_type character varying(50),
    entity_id integer,
    country_code character varying(5),
    grade_id integer,
    topic_id integer,
    subtopic_id integer,
    metadata jsonb,
    ip_country character varying(2),
    user_agent text,
    referrer character varying(500),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: behavior_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.behavior_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: behavior_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.behavior_events_id_seq OWNED BY public.behavior_events.id;


--
-- Name: competencies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.competencies (
    id integer NOT NULL,
    curriculum_id integer NOT NULL,
    code character varying(20) NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL
);


--
-- Name: competencies_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.competencies_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: competencies_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.competencies_id_seq OWNED BY public.competencies.id;


--
-- Name: competency_translations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.competency_translations (
    id integer NOT NULL,
    competency_id integer NOT NULL,
    language_id integer NOT NULL,
    name character varying(500) NOT NULL,
    description text
);


--
-- Name: competency_translations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.competency_translations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: competency_translations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.competency_translations_id_seq OWNED BY public.competency_translations.id;


--
-- Name: content_relations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.content_relations (
    id integer NOT NULL,
    source_type character varying(20) NOT NULL,
    source_id integer NOT NULL,
    target_type character varying(20) NOT NULL,
    target_id integer NOT NULL,
    relation_type character varying(30) NOT NULL,
    label character varying(200),
    sort_order integer DEFAULT 5 NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT content_relations_relation_type_check CHECK (((relation_type)::text = ANY ((ARRAY['prerequisite'::character varying, 'follows_from'::character varying, 'inverse_op'::character varying, 'extension'::character varying, 'same_sense'::character varying, 'parallel'::character varying, 'applied_in'::character varying, 'supports'::character varying])::text[]))),
    CONSTRAINT content_relations_source_type_check CHECK (((source_type)::text = ANY ((ARRAY['topic'::character varying, 'subtopic'::character varying])::text[]))),
    CONSTRAINT content_relations_target_type_check CHECK (((target_type)::text = ANY ((ARRAY['topic'::character varying, 'subtopic'::character varying])::text[])))
);


--
-- Name: content_relations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.content_relations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: content_relations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.content_relations_id_seq OWNED BY public.content_relations.id;


--
-- Name: content_sense_translations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.content_sense_translations (
    id integer NOT NULL,
    content_sense_id integer NOT NULL,
    language_id integer NOT NULL,
    name character varying(200) NOT NULL,
    description text
);


--
-- Name: content_sense_translations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.content_sense_translations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: content_sense_translations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.content_sense_translations_id_seq OWNED BY public.content_sense_translations.id;


--
-- Name: content_senses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.content_senses (
    id integer NOT NULL,
    subject_id integer NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    curriculum_id integer
);


--
-- Name: COLUMN content_senses.curriculum_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.content_senses.curriculum_id IS 'Currículo oficial al que pertenecen estos ejes/sentidos.
     España LOMLOE: CE1-CE8 (Real Decreto 157/2022)
     Argentina NAP: 3 ejes (2004/2012)
     Brasil BNCC: 5 unidades temáticas (2017)
     Chile Bases Curriculares: 5 ejes (2012)
     NULL = sentido transversal no vinculado a currículo específico';


--
-- Name: content_senses_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.content_senses_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: content_senses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.content_senses_id_seq OWNED BY public.content_senses.id;


--
-- Name: content_subtopic_translations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.content_subtopic_translations (
    id integer NOT NULL,
    content_subtopic_id integer NOT NULL,
    language_id integer NOT NULL,
    name character varying(200) NOT NULL,
    description text
);


--
-- Name: content_subtopic_translations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.content_subtopic_translations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: content_subtopic_translations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.content_subtopic_translations_id_seq OWNED BY public.content_subtopic_translations.id;


--
-- Name: content_subtopics; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.content_subtopics (
    id integer NOT NULL,
    content_topic_id integer NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL
);


--
-- Name: content_subtopics_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.content_subtopics_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: content_subtopics_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.content_subtopics_id_seq OWNED BY public.content_subtopics.id;


--
-- Name: content_topic_translations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.content_topic_translations (
    id integer NOT NULL,
    content_topic_id integer NOT NULL,
    language_id integer NOT NULL,
    name character varying(200) NOT NULL,
    description text
);


--
-- Name: content_topic_translations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.content_topic_translations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: content_topic_translations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.content_topic_translations_id_seq OWNED BY public.content_topic_translations.id;


--
-- Name: content_topics; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.content_topics (
    id integer NOT NULL,
    content_sense_id integer NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL
);


--
-- Name: content_topics_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.content_topics_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: content_topics_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.content_topics_id_seq OWNED BY public.content_topics.id;


--
-- Name: countries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.countries (
    id integer NOT NULL,
    code character varying(2) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: countries_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.countries_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: countries_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.countries_id_seq OWNED BY public.countries.id;


--
-- Name: country_translations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.country_translations (
    id integer NOT NULL,
    country_id integer NOT NULL,
    language_id integer NOT NULL,
    name character varying(100) NOT NULL
);


--
-- Name: country_translations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.country_translations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: country_translations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.country_translations_id_seq OWNED BY public.country_translations.id;


--
-- Name: curricula; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.curricula (
    id integer NOT NULL,
    country_id integer,
    region_id integer,
    start_year integer,
    end_year integer,
    official_url text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: curricula_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.curricula_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: curricula_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.curricula_id_seq OWNED BY public.curricula.id;


--
-- Name: curriculum_translations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.curriculum_translations (
    id integer NOT NULL,
    curriculum_id integer NOT NULL,
    language_id integer NOT NULL,
    name character varying(200) NOT NULL,
    description text
);


--
-- Name: curriculum_translations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.curriculum_translations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: curriculum_translations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.curriculum_translations_id_seq OWNED BY public.curriculum_translations.id;


--
-- Name: cycle_translations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cycle_translations (
    id integer NOT NULL,
    cycle_id integer NOT NULL,
    language_id integer NOT NULL,
    name character varying(100) NOT NULL
);


--
-- Name: cycle_translations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.cycle_translations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: cycle_translations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.cycle_translations_id_seq OWNED BY public.cycle_translations.id;


--
-- Name: cycles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cycles (
    id integer NOT NULL,
    educational_level_id integer NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    curriculum_id integer
);


--
-- Name: cycles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.cycles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: cycles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.cycles_id_seq OWNED BY public.cycles.id;


--
-- Name: directus_access; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_access (
    id uuid NOT NULL,
    role uuid,
    "user" uuid,
    policy uuid NOT NULL,
    sort integer
);


--
-- Name: directus_activity; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_activity (
    id integer NOT NULL,
    action character varying(45) NOT NULL,
    "user" uuid,
    "timestamp" timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ip character varying(50),
    user_agent text,
    collection character varying(64) NOT NULL,
    item character varying(255) NOT NULL,
    origin character varying(255)
);


--
-- Name: directus_activity_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.directus_activity_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: directus_activity_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.directus_activity_id_seq OWNED BY public.directus_activity.id;


--
-- Name: directus_collections; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_collections (
    collection character varying(64) NOT NULL,
    icon character varying(64),
    note text,
    display_template character varying(255),
    hidden boolean DEFAULT false NOT NULL,
    singleton boolean DEFAULT false NOT NULL,
    translations json,
    archive_field character varying(64),
    archive_app_filter boolean DEFAULT true NOT NULL,
    archive_value character varying(255),
    unarchive_value character varying(255),
    sort_field character varying(64),
    accountability character varying(255) DEFAULT 'all'::character varying,
    color character varying(255),
    item_duplication_fields json,
    sort integer,
    "group" character varying(64),
    collapse character varying(255) DEFAULT 'open'::character varying NOT NULL,
    preview_url character varying(255),
    versioning boolean DEFAULT false NOT NULL
);


--
-- Name: directus_comments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_comments (
    id uuid NOT NULL,
    collection character varying(64) NOT NULL,
    item character varying(255) NOT NULL,
    comment text NOT NULL,
    date_created timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    date_updated timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    user_created uuid,
    user_updated uuid
);


--
-- Name: directus_dashboards; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_dashboards (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    icon character varying(64) DEFAULT 'dashboard'::character varying NOT NULL,
    note text,
    date_created timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    user_created uuid,
    color character varying(255)
);


--
-- Name: directus_extensions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_extensions (
    enabled boolean DEFAULT true NOT NULL,
    id uuid NOT NULL,
    folder character varying(255) NOT NULL,
    source character varying(255) NOT NULL,
    bundle uuid
);


--
-- Name: directus_fields; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_fields (
    id integer NOT NULL,
    collection character varying(64) NOT NULL,
    field character varying(64) NOT NULL,
    special character varying(64),
    interface character varying(64),
    options json,
    display character varying(64),
    display_options json,
    readonly boolean DEFAULT false NOT NULL,
    hidden boolean DEFAULT false NOT NULL,
    sort integer,
    width character varying(30) DEFAULT 'full'::character varying,
    translations json,
    note text,
    conditions json,
    required boolean DEFAULT false,
    "group" character varying(64),
    validation json,
    validation_message text
);


--
-- Name: directus_fields_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.directus_fields_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: directus_fields_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.directus_fields_id_seq OWNED BY public.directus_fields.id;


--
-- Name: directus_files; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_files (
    id uuid NOT NULL,
    storage character varying(255) NOT NULL,
    filename_disk character varying(255),
    filename_download character varying(255) NOT NULL,
    title character varying(255),
    type character varying(255),
    folder uuid,
    uploaded_by uuid,
    created_on timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    modified_by uuid,
    modified_on timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    charset character varying(50),
    filesize bigint,
    width integer,
    height integer,
    duration integer,
    embed character varying(200),
    description text,
    location text,
    tags text,
    metadata json,
    focal_point_x integer,
    focal_point_y integer,
    tus_id character varying(64),
    tus_data json,
    uploaded_on timestamp with time zone
);


--
-- Name: directus_flows; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_flows (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    icon character varying(64),
    color character varying(255),
    description text,
    status character varying(255) DEFAULT 'active'::character varying NOT NULL,
    trigger character varying(255),
    accountability character varying(255) DEFAULT 'all'::character varying,
    options json,
    operation uuid,
    date_created timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    user_created uuid
);


--
-- Name: directus_folders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_folders (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    parent uuid
);


--
-- Name: directus_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_migrations (
    version character varying(255) NOT NULL,
    name character varying(255) NOT NULL,
    "timestamp" timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: directus_notifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_notifications (
    id integer NOT NULL,
    "timestamp" timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    status character varying(255) DEFAULT 'inbox'::character varying,
    recipient uuid NOT NULL,
    sender uuid,
    subject character varying(255) NOT NULL,
    message text,
    collection character varying(64),
    item character varying(255)
);


--
-- Name: directus_notifications_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.directus_notifications_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: directus_notifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.directus_notifications_id_seq OWNED BY public.directus_notifications.id;


--
-- Name: directus_operations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_operations (
    id uuid NOT NULL,
    name character varying(255),
    key character varying(255) NOT NULL,
    type character varying(255) NOT NULL,
    position_x integer NOT NULL,
    position_y integer NOT NULL,
    options json,
    resolve uuid,
    reject uuid,
    flow uuid NOT NULL,
    date_created timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    user_created uuid
);


--
-- Name: directus_panels; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_panels (
    id uuid NOT NULL,
    dashboard uuid NOT NULL,
    name character varying(255),
    icon character varying(64) DEFAULT NULL::character varying,
    color character varying(10),
    show_header boolean DEFAULT false NOT NULL,
    note text,
    type character varying(255) NOT NULL,
    position_x integer NOT NULL,
    position_y integer NOT NULL,
    width integer NOT NULL,
    height integer NOT NULL,
    options json,
    date_created timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    user_created uuid
);


--
-- Name: directus_permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_permissions (
    id integer NOT NULL,
    collection character varying(64) NOT NULL,
    action character varying(10) NOT NULL,
    permissions json,
    validation json,
    presets json,
    fields text,
    policy uuid NOT NULL
);


--
-- Name: directus_permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.directus_permissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: directus_permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.directus_permissions_id_seq OWNED BY public.directus_permissions.id;


--
-- Name: directus_policies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_policies (
    id uuid NOT NULL,
    name character varying(100) NOT NULL,
    icon character varying(64) DEFAULT 'badge'::character varying NOT NULL,
    description text,
    ip_access text,
    enforce_tfa boolean DEFAULT false NOT NULL,
    admin_access boolean DEFAULT false NOT NULL,
    app_access boolean DEFAULT false NOT NULL
);


--
-- Name: directus_presets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_presets (
    id integer NOT NULL,
    bookmark character varying(255),
    "user" uuid,
    role uuid,
    collection character varying(64),
    search character varying(100),
    layout character varying(100) DEFAULT 'tabular'::character varying,
    layout_query json,
    layout_options json,
    refresh_interval integer,
    filter json,
    icon character varying(64) DEFAULT 'bookmark'::character varying,
    color character varying(255)
);


--
-- Name: directus_presets_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.directus_presets_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: directus_presets_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.directus_presets_id_seq OWNED BY public.directus_presets.id;


--
-- Name: directus_relations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_relations (
    id integer NOT NULL,
    many_collection character varying(64) NOT NULL,
    many_field character varying(64) NOT NULL,
    one_collection character varying(64),
    one_field character varying(64),
    one_collection_field character varying(64),
    one_allowed_collections text,
    junction_field character varying(64),
    sort_field character varying(64),
    one_deselect_action character varying(255) DEFAULT 'nullify'::character varying NOT NULL
);


--
-- Name: directus_relations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.directus_relations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: directus_relations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.directus_relations_id_seq OWNED BY public.directus_relations.id;


--
-- Name: directus_revisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_revisions (
    id integer NOT NULL,
    activity integer NOT NULL,
    collection character varying(64) NOT NULL,
    item character varying(255) NOT NULL,
    data json,
    delta json,
    parent integer,
    version uuid
);


--
-- Name: directus_revisions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.directus_revisions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: directus_revisions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.directus_revisions_id_seq OWNED BY public.directus_revisions.id;


--
-- Name: directus_roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_roles (
    id uuid NOT NULL,
    name character varying(100) NOT NULL,
    icon character varying(64) DEFAULT 'supervised_user_circle'::character varying NOT NULL,
    description text,
    parent uuid
);


--
-- Name: directus_sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_sessions (
    token character varying(64) NOT NULL,
    "user" uuid,
    expires timestamp with time zone NOT NULL,
    ip character varying(255),
    user_agent text,
    share uuid,
    origin character varying(255),
    next_token character varying(64)
);


--
-- Name: directus_settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_settings (
    id integer NOT NULL,
    project_name character varying(100) DEFAULT 'Directus'::character varying NOT NULL,
    project_url character varying(255),
    project_color character varying(255) DEFAULT '#6644FF'::character varying NOT NULL,
    project_logo uuid,
    public_foreground uuid,
    public_background uuid,
    public_note text,
    auth_login_attempts integer DEFAULT 25,
    auth_password_policy character varying(100),
    storage_asset_transform character varying(7) DEFAULT 'all'::character varying,
    storage_asset_presets json,
    custom_css text,
    storage_default_folder uuid,
    basemaps json,
    mapbox_key character varying(255),
    module_bar json,
    project_descriptor character varying(100),
    default_language character varying(255) DEFAULT 'en-US'::character varying NOT NULL,
    custom_aspect_ratios json,
    public_favicon uuid,
    default_appearance character varying(255) DEFAULT 'auto'::character varying NOT NULL,
    default_theme_light character varying(255),
    theme_light_overrides json,
    default_theme_dark character varying(255),
    theme_dark_overrides json,
    report_error_url character varying(255),
    report_bug_url character varying(255),
    report_feature_url character varying(255),
    public_registration boolean DEFAULT false NOT NULL,
    public_registration_verify_email boolean DEFAULT true NOT NULL,
    public_registration_role uuid,
    public_registration_email_filter json
);


--
-- Name: directus_settings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.directus_settings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: directus_settings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.directus_settings_id_seq OWNED BY public.directus_settings.id;


--
-- Name: directus_shares; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_shares (
    id uuid NOT NULL,
    name character varying(255),
    collection character varying(64) NOT NULL,
    item character varying(255) NOT NULL,
    role uuid,
    password character varying(255),
    user_created uuid,
    date_created timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    date_start timestamp with time zone,
    date_end timestamp with time zone,
    times_used integer DEFAULT 0,
    max_uses integer
);


--
-- Name: directus_translations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_translations (
    id uuid NOT NULL,
    language character varying(255) NOT NULL,
    key character varying(255) NOT NULL,
    value text NOT NULL
);


--
-- Name: directus_users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_users (
    id uuid NOT NULL,
    first_name character varying(50),
    last_name character varying(50),
    email character varying(128),
    password character varying(255),
    location character varying(255),
    title character varying(50),
    description text,
    tags json,
    avatar uuid,
    language character varying(255) DEFAULT NULL::character varying,
    tfa_secret character varying(255),
    status character varying(16) DEFAULT 'active'::character varying NOT NULL,
    role uuid,
    token character varying(255),
    last_access timestamp with time zone,
    last_page character varying(255),
    provider character varying(128) DEFAULT 'default'::character varying NOT NULL,
    external_identifier character varying(255),
    auth_data json,
    email_notifications boolean DEFAULT true,
    appearance character varying(255),
    theme_dark character varying(255),
    theme_light character varying(255),
    theme_light_overrides json,
    theme_dark_overrides json
);


--
-- Name: directus_versions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_versions (
    id uuid NOT NULL,
    key character varying(64) NOT NULL,
    name character varying(255),
    collection character varying(64) NOT NULL,
    item character varying(255) NOT NULL,
    hash character varying(255),
    date_created timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    date_updated timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    user_created uuid,
    user_updated uuid,
    delta json
);


--
-- Name: directus_webhooks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.directus_webhooks (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    method character varying(10) DEFAULT 'POST'::character varying NOT NULL,
    url character varying(255) NOT NULL,
    status character varying(10) DEFAULT 'active'::character varying NOT NULL,
    data boolean DEFAULT true NOT NULL,
    actions character varying(100) NOT NULL,
    collections character varying(255) NOT NULL,
    headers json,
    was_active_before_deprecation boolean DEFAULT false NOT NULL,
    migrated_flow uuid
);


--
-- Name: directus_webhooks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.directus_webhooks_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: directus_webhooks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.directus_webhooks_id_seq OWNED BY public.directus_webhooks.id;


--
-- Name: downloads; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.downloads (
    id integer NOT NULL,
    user_id integer NOT NULL,
    resource_id integer NOT NULL,
    download_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: downloads_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.downloads_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: downloads_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.downloads_id_seq OWNED BY public.downloads.id;


--
-- Name: educational_level_translations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.educational_level_translations (
    id integer NOT NULL,
    educational_level_id integer NOT NULL,
    language_id integer NOT NULL,
    name character varying(100) NOT NULL
);


--
-- Name: educational_level_translations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.educational_level_translations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: educational_level_translations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.educational_level_translations_id_seq OWNED BY public.educational_level_translations.id;


--
-- Name: educational_levels; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.educational_levels (
    id integer NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL
);


--
-- Name: educational_levels_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.educational_levels_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: educational_levels_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.educational_levels_id_seq OWNED BY public.educational_levels.id;


--
-- Name: evaluation_criteria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.evaluation_criteria (
    id integer NOT NULL,
    competency_id integer NOT NULL,
    grade_id integer,
    code character varying(20),
    sort_order integer DEFAULT 0 NOT NULL
);


--
-- Name: evaluation_criteria_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.evaluation_criteria_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: evaluation_criteria_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.evaluation_criteria_id_seq OWNED BY public.evaluation_criteria.id;


--
-- Name: evaluation_criterion_translations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.evaluation_criterion_translations (
    id integer NOT NULL,
    evaluation_criterion_id integer NOT NULL,
    language_id integer NOT NULL,
    description text NOT NULL
);


--
-- Name: evaluation_criterion_translations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.evaluation_criterion_translations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: evaluation_criterion_translations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.evaluation_criterion_translations_id_seq OWNED BY public.evaluation_criterion_translations.id;


--
-- Name: exercise_results; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.exercise_results (
    id integer NOT NULL,
    session_id integer NOT NULL,
    exercise_order integer DEFAULT 1 NOT NULL,
    exercise_data jsonb NOT NULL,
    user_answer text,
    is_correct boolean,
    time_spent_seconds integer,
    feedback_shown text,
    answered_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: exercise_results_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.exercise_results_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: exercise_results_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.exercise_results_id_seq OWNED BY public.exercise_results.id;


--
-- Name: exercise_sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.exercise_sessions (
    id integer NOT NULL,
    user_id integer NOT NULL,
    grade_id integer,
    content_topic_id integer,
    content_subtopic_id integer,
    exercise_type character varying(50) NOT NULL,
    difficulty_level character varying(20) DEFAULT 'medium'::character varying,
    total_exercises integer DEFAULT 0 NOT NULL,
    correct_answers integer DEFAULT 0 NOT NULL,
    incorrect_answers integer DEFAULT 0 NOT NULL,
    skipped integer DEFAULT 0 NOT NULL,
    started_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    completed_at timestamp without time zone,
    duration_seconds integer,
    status character varying(20) DEFAULT 'in_progress'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: exercise_sessions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.exercise_sessions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: exercise_sessions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.exercise_sessions_id_seq OWNED BY public.exercise_sessions.id;


--
-- Name: grade_translations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.grade_translations (
    id integer NOT NULL,
    grade_id integer NOT NULL,
    language_id integer NOT NULL,
    name character varying(50) NOT NULL
);


--
-- Name: grade_translations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.grade_translations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: grade_translations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.grade_translations_id_seq OWNED BY public.grade_translations.id;


--
-- Name: grades; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.grades (
    id integer NOT NULL,
    cycle_id integer,
    sort_order integer DEFAULT 0 NOT NULL
);


--
-- Name: grades_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.grades_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: grades_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.grades_id_seq OWNED BY public.grades.id;


--
-- Name: grading_results; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.grading_results (
    id integer NOT NULL,
    submission_id integer NOT NULL,
    exercise_order integer NOT NULL,
    exercise_label character varying(20),
    detected_answer text,
    correct_answer text NOT NULL,
    is_correct boolean,
    confidence numeric(4,3),
    error_type character varying(50),
    feedback_short text,
    feedback_detailed text,
    ai_response_raw jsonb,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: grading_results_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.grading_results_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: grading_results_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.grading_results_id_seq OWNED BY public.grading_results.id;


--
-- Name: grading_submissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.grading_submissions (
    id integer NOT NULL,
    user_id integer NOT NULL,
    resource_id integer NOT NULL,
    image_path character varying(500) NOT NULL,
    image_url character varying(500),
    status character varying(30) DEFAULT 'pending'::character varying NOT NULL,
    failure_reason character varying(200),
    total_exercises integer,
    correct_count integer,
    incorrect_count integer,
    score_percentage numeric(5,2),
    user_tier character varying(20) DEFAULT 'free'::character varying NOT NULL,
    submitted_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    processed_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: grading_submissions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.grading_submissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: grading_submissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.grading_submissions_id_seq OWNED BY public.grading_submissions.id;


--
-- Name: languages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.languages (
    id integer NOT NULL,
    code character varying(5) NOT NULL,
    name character varying(50) NOT NULL,
    is_default boolean DEFAULT false
);


--
-- Name: languages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.languages_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: languages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.languages_id_seq OWNED BY public.languages.id;


--
-- Name: plan_pricing; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plan_pricing (
    id integer NOT NULL,
    plan_id integer NOT NULL,
    country_id integer NOT NULL,
    currency character varying(3) NOT NULL,
    price_monthly numeric(10,2),
    price_yearly numeric(10,2),
    stripe_price_id_monthly character varying(100),
    stripe_price_id_yearly character varying(100),
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: plan_pricing_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plan_pricing_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: plan_pricing_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plan_pricing_id_seq OWNED BY public.plan_pricing.id;


--
-- Name: qr_redirects; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.qr_redirects (
    id integer NOT NULL,
    short_code character varying(12) NOT NULL,
    resource_id integer NOT NULL,
    target_url character varying(500) NOT NULL,
    is_active boolean DEFAULT true,
    scan_count integer DEFAULT 0,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: qr_redirects_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.qr_redirects_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: qr_redirects_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.qr_redirects_id_seq OWNED BY public.qr_redirects.id;


--
-- Name: region_translations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.region_translations (
    id integer NOT NULL,
    region_id integer NOT NULL,
    language_id integer NOT NULL,
    name character varying(100) NOT NULL
);


--
-- Name: region_translations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.region_translations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: region_translations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.region_translations_id_seq OWNED BY public.region_translations.id;


--
-- Name: regions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.regions (
    id integer NOT NULL,
    country_id integer NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: regions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.regions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: regions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.regions_id_seq OWNED BY public.regions.id;


--
-- Name: resource_embeddings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.resource_embeddings (
    id integer NOT NULL,
    resource_id integer NOT NULL,
    embedding public.vector(1536),
    model_used character varying(100),
    embedding_text text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: resource_embeddings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.resource_embeddings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: resource_embeddings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.resource_embeddings_id_seq OWNED BY public.resource_embeddings.id;


--
-- Name: resource_taxonomies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.resource_taxonomies (
    resource_id integer NOT NULL,
    taxonomy_type character varying(50) NOT NULL,
    taxonomy_id integer NOT NULL
);


--
-- Name: resource_type_translations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.resource_type_translations (
    id integer NOT NULL,
    resource_type_id integer NOT NULL,
    language_id integer NOT NULL,
    name character varying(100) NOT NULL
);


--
-- Name: resource_type_translations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.resource_type_translations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: resource_type_translations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.resource_type_translations_id_seq OWNED BY public.resource_type_translations.id;


--
-- Name: resource_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.resource_types (
    id integer NOT NULL
);


--
-- Name: resource_types_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.resource_types_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: resource_types_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.resource_types_id_seq OWNED BY public.resource_types.id;


--
-- Name: resources; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.resources (
    id integer NOT NULL,
    title character varying(500) NOT NULL,
    description text,
    resource_type_id integer NOT NULL,
    file_path character varying(500) NOT NULL,
    preview_path character varying(500),
    is_premium boolean DEFAULT false,
    download_count integer DEFAULT 0,
    created_by integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: resources_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.resources_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: resources_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.resources_id_seq OWNED BY public.resources.id;


--
-- Name: search_keywords; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.search_keywords (
    id integer NOT NULL,
    keyword character varying(255) NOT NULL,
    resource_id integer NOT NULL,
    volume integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: search_keywords_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.search_keywords_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: search_keywords_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.search_keywords_id_seq OWNED BY public.search_keywords.id;


--
-- Name: seo_urls; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.seo_urls (
    id integer NOT NULL,
    resource_id integer NOT NULL,
    url_path character varying(500) NOT NULL,
    meta_title character varying(255),
    meta_description text,
    keywords text,
    search_volume integer,
    keyword_intent character varying(30),
    schema_markup jsonb,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: seo_urls_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seo_urls_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seo_urls_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.seo_urls_id_seq OWNED BY public.seo_urls.id;


--
-- Name: subject_translations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.subject_translations (
    id integer NOT NULL,
    subject_id integer NOT NULL,
    language_id integer NOT NULL,
    name character varying(100) NOT NULL
);


--
-- Name: subject_translations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.subject_translations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: subject_translations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.subject_translations_id_seq OWNED BY public.subject_translations.id;


--
-- Name: subjects; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.subjects (
    id integer NOT NULL
);


--
-- Name: subjects_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.subjects_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: subjects_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.subjects_id_seq OWNED BY public.subjects.id;


--
-- Name: subscription_plans; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.subscription_plans (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    price_monthly numeric(10,2),
    price_yearly numeric(10,2),
    max_downloads integer,
    features jsonb,
    is_active boolean DEFAULT true
);


--
-- Name: subscription_plans_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.subscription_plans_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: subscription_plans_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.subscription_plans_id_seq OWNED BY public.subscription_plans.id;


--
-- Name: user_favorites; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_favorites (
    id integer NOT NULL,
    user_id integer NOT NULL,
    resource_id integer NOT NULL,
    collection_name character varying(100),
    personal_note text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: user_favorites_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_favorites_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_favorites_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_favorites_id_seq OWNED BY public.user_favorites.id;


--
-- Name: user_subscriptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_subscriptions (
    id integer NOT NULL,
    user_id integer NOT NULL,
    plan_id integer NOT NULL,
    start_date date NOT NULL,
    end_date date,
    status character varying(20) DEFAULT 'active'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: user_subscriptions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_subscriptions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_subscriptions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_subscriptions_id_seq OWNED BY public.user_subscriptions.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id integer NOT NULL,
    email character varying(255) NOT NULL,
    password_hash character varying(255) NOT NULL,
    first_name character varying(100),
    last_name character varying(100),
    default_role character varying(20) DEFAULT 'teacher'::character varying NOT NULL,
    subscription_tier character varying(20) DEFAULT 'free'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    roles text[] DEFAULT ARRAY['parent'::text] NOT NULL,
    avatar_url character varying(500),
    auth_provider character varying(20) DEFAULT 'email'::character varying,
    CONSTRAINT users_default_role_check CHECK (((default_role)::text = ANY ((ARRAY['parent'::character varying, 'teacher'::character varying, 'admin'::character varying])::text[])))
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: v_error_analytics; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_error_analytics AS
 SELECT r.resource_id,
    res.title AS resource_title,
    gr.exercise_order,
    gr.error_type,
    count(*) AS total_occurrences,
    round((avg(
        CASE
            WHEN gr.is_correct THEN 1.0
            ELSE 0.0
        END) * (100)::numeric), 2) AS success_rate_pct
   FROM (((public.grading_results gr
     JOIN public.grading_submissions gs ON ((gr.submission_id = gs.id)))
     JOIN public.resource_taxonomies r ON ((r.resource_id = gs.resource_id)))
     JOIN public.resources res ON ((res.id = gs.resource_id)))
  WHERE ((gs.status)::text = 'completed'::text)
  GROUP BY r.resource_id, res.title, gr.exercise_order, gr.error_type;


--
-- Name: v_related_topics; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_related_topics AS
 SELECT id,
    source_type,
    source_id,
    target_type,
    target_id,
    relation_type,
    label,
    sort_order,
    COALESCE(( SELECT ctt.name
           FROM public.content_topic_translations ctt
          WHERE (ctt.content_topic_id = cr.target_id)
         LIMIT 1), ( SELECT cst.name
           FROM public.content_subtopic_translations cst
          WHERE (cst.content_subtopic_id = cr.target_id)
         LIMIT 1)) AS target_name,
        CASE
            WHEN ((target_type)::text = 'topic'::text) THEN ( SELECT cst2.name
               FROM ((public.content_topics ct2
                 JOIN public.content_senses cs2 ON ((cs2.id = ct2.content_sense_id)))
                 JOIN public.content_sense_translations cst2 ON ((cst2.content_sense_id = cs2.id)))
              WHERE (ct2.id = cr.target_id)
             LIMIT 1)
            ELSE NULL::character varying
        END AS target_sense_name
   FROM public.content_relations cr;


--
-- Name: v_user_collections; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_user_collections AS
 SELECT user_id,
    COALESCE(collection_name, 'Sin colección'::character varying) AS collection_name,
    count(*) AS resource_count,
    max(created_at) AS last_updated
   FROM public.user_favorites
  GROUP BY user_id, collection_name;


--
-- Name: v_users_admin; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_users_admin AS
 SELECT u.id,
    u.email,
    u.first_name,
    u.last_name,
    u.default_role,
    u.roles,
    u.subscription_tier,
    u.auth_provider,
    u.created_at,
    us.status AS subscription_status,
    us.end_date AS subscription_end_date
   FROM (public.users u
     LEFT JOIN public.user_subscriptions us ON (((us.user_id = u.id) AND ((us.status)::text = 'active'::text))))
  ORDER BY u.created_at DESC;


--
-- Name: behavior_events id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.behavior_events ALTER COLUMN id SET DEFAULT nextval('public.behavior_events_id_seq'::regclass);


--
-- Name: competencies id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competencies ALTER COLUMN id SET DEFAULT nextval('public.competencies_id_seq'::regclass);


--
-- Name: competency_translations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competency_translations ALTER COLUMN id SET DEFAULT nextval('public.competency_translations_id_seq'::regclass);


--
-- Name: content_relations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_relations ALTER COLUMN id SET DEFAULT nextval('public.content_relations_id_seq'::regclass);


--
-- Name: content_sense_translations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_sense_translations ALTER COLUMN id SET DEFAULT nextval('public.content_sense_translations_id_seq'::regclass);


--
-- Name: content_senses id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_senses ALTER COLUMN id SET DEFAULT nextval('public.content_senses_id_seq'::regclass);


--
-- Name: content_subtopic_translations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_subtopic_translations ALTER COLUMN id SET DEFAULT nextval('public.content_subtopic_translations_id_seq'::regclass);


--
-- Name: content_subtopics id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_subtopics ALTER COLUMN id SET DEFAULT nextval('public.content_subtopics_id_seq'::regclass);


--
-- Name: content_topic_translations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_topic_translations ALTER COLUMN id SET DEFAULT nextval('public.content_topic_translations_id_seq'::regclass);


--
-- Name: content_topics id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_topics ALTER COLUMN id SET DEFAULT nextval('public.content_topics_id_seq'::regclass);


--
-- Name: countries id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.countries ALTER COLUMN id SET DEFAULT nextval('public.countries_id_seq'::regclass);


--
-- Name: country_translations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.country_translations ALTER COLUMN id SET DEFAULT nextval('public.country_translations_id_seq'::regclass);


--
-- Name: curricula id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.curricula ALTER COLUMN id SET DEFAULT nextval('public.curricula_id_seq'::regclass);


--
-- Name: curriculum_translations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.curriculum_translations ALTER COLUMN id SET DEFAULT nextval('public.curriculum_translations_id_seq'::regclass);


--
-- Name: cycle_translations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cycle_translations ALTER COLUMN id SET DEFAULT nextval('public.cycle_translations_id_seq'::regclass);


--
-- Name: cycles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cycles ALTER COLUMN id SET DEFAULT nextval('public.cycles_id_seq'::regclass);


--
-- Name: directus_activity id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_activity ALTER COLUMN id SET DEFAULT nextval('public.directus_activity_id_seq'::regclass);


--
-- Name: directus_fields id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_fields ALTER COLUMN id SET DEFAULT nextval('public.directus_fields_id_seq'::regclass);


--
-- Name: directus_notifications id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_notifications ALTER COLUMN id SET DEFAULT nextval('public.directus_notifications_id_seq'::regclass);


--
-- Name: directus_permissions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_permissions ALTER COLUMN id SET DEFAULT nextval('public.directus_permissions_id_seq'::regclass);


--
-- Name: directus_presets id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_presets ALTER COLUMN id SET DEFAULT nextval('public.directus_presets_id_seq'::regclass);


--
-- Name: directus_relations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_relations ALTER COLUMN id SET DEFAULT nextval('public.directus_relations_id_seq'::regclass);


--
-- Name: directus_revisions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_revisions ALTER COLUMN id SET DEFAULT nextval('public.directus_revisions_id_seq'::regclass);


--
-- Name: directus_settings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_settings ALTER COLUMN id SET DEFAULT nextval('public.directus_settings_id_seq'::regclass);


--
-- Name: directus_webhooks id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_webhooks ALTER COLUMN id SET DEFAULT nextval('public.directus_webhooks_id_seq'::regclass);


--
-- Name: downloads id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.downloads ALTER COLUMN id SET DEFAULT nextval('public.downloads_id_seq'::regclass);


--
-- Name: educational_level_translations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.educational_level_translations ALTER COLUMN id SET DEFAULT nextval('public.educational_level_translations_id_seq'::regclass);


--
-- Name: educational_levels id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.educational_levels ALTER COLUMN id SET DEFAULT nextval('public.educational_levels_id_seq'::regclass);


--
-- Name: evaluation_criteria id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_criteria ALTER COLUMN id SET DEFAULT nextval('public.evaluation_criteria_id_seq'::regclass);


--
-- Name: evaluation_criterion_translations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_criterion_translations ALTER COLUMN id SET DEFAULT nextval('public.evaluation_criterion_translations_id_seq'::regclass);


--
-- Name: exercise_results id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exercise_results ALTER COLUMN id SET DEFAULT nextval('public.exercise_results_id_seq'::regclass);


--
-- Name: exercise_sessions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exercise_sessions ALTER COLUMN id SET DEFAULT nextval('public.exercise_sessions_id_seq'::regclass);


--
-- Name: grade_translations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grade_translations ALTER COLUMN id SET DEFAULT nextval('public.grade_translations_id_seq'::regclass);


--
-- Name: grades id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grades ALTER COLUMN id SET DEFAULT nextval('public.grades_id_seq'::regclass);


--
-- Name: grading_results id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grading_results ALTER COLUMN id SET DEFAULT nextval('public.grading_results_id_seq'::regclass);


--
-- Name: grading_submissions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grading_submissions ALTER COLUMN id SET DEFAULT nextval('public.grading_submissions_id_seq'::regclass);


--
-- Name: languages id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.languages ALTER COLUMN id SET DEFAULT nextval('public.languages_id_seq'::regclass);


--
-- Name: plan_pricing id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plan_pricing ALTER COLUMN id SET DEFAULT nextval('public.plan_pricing_id_seq'::regclass);


--
-- Name: qr_redirects id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.qr_redirects ALTER COLUMN id SET DEFAULT nextval('public.qr_redirects_id_seq'::regclass);


--
-- Name: region_translations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.region_translations ALTER COLUMN id SET DEFAULT nextval('public.region_translations_id_seq'::regclass);


--
-- Name: regions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.regions ALTER COLUMN id SET DEFAULT nextval('public.regions_id_seq'::regclass);


--
-- Name: resource_embeddings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resource_embeddings ALTER COLUMN id SET DEFAULT nextval('public.resource_embeddings_id_seq'::regclass);


--
-- Name: resource_type_translations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resource_type_translations ALTER COLUMN id SET DEFAULT nextval('public.resource_type_translations_id_seq'::regclass);


--
-- Name: resource_types id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resource_types ALTER COLUMN id SET DEFAULT nextval('public.resource_types_id_seq'::regclass);


--
-- Name: resources id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resources ALTER COLUMN id SET DEFAULT nextval('public.resources_id_seq'::regclass);


--
-- Name: search_keywords id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.search_keywords ALTER COLUMN id SET DEFAULT nextval('public.search_keywords_id_seq'::regclass);


--
-- Name: seo_urls id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.seo_urls ALTER COLUMN id SET DEFAULT nextval('public.seo_urls_id_seq'::regclass);


--
-- Name: subject_translations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subject_translations ALTER COLUMN id SET DEFAULT nextval('public.subject_translations_id_seq'::regclass);


--
-- Name: subjects id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subjects ALTER COLUMN id SET DEFAULT nextval('public.subjects_id_seq'::regclass);


--
-- Name: subscription_plans id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_plans ALTER COLUMN id SET DEFAULT nextval('public.subscription_plans_id_seq'::regclass);


--
-- Name: user_favorites id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_favorites ALTER COLUMN id SET DEFAULT nextval('public.user_favorites_id_seq'::regclass);


--
-- Name: user_subscriptions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_subscriptions ALTER COLUMN id SET DEFAULT nextval('public.user_subscriptions_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: behavior_events; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.behavior_events (id, user_id, session_token, event_type, entity_type, entity_id, country_code, grade_id, topic_id, subtopic_id, metadata, ip_country, user_agent, referrer, created_at) FROM stdin;
\.


--
-- Data for Name: competencies; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.competencies (id, curriculum_id, code, sort_order) FROM stdin;
1	1	CE1	1
2	1	CE2	2
3	1	CE3	3
4	1	CE4	4
5	1	CE5	5
6	1	CE6	6
7	1	CE7	7
8	1	CE8	8
9	2	RP	1
10	2	CM	2
11	2	RA	3
12	3	CM1	1
13	3	CM2	2
14	3	CM3	3
15	3	CM4	4
16	3	CM5	5
17	4	RP	1
18	4	RM	2
19	4	CM	3
20	4	MO	4
21	4	RE	5
22	5	RAZ	1
23	5	COM	2
24	5	RPO	3
25	6	C1	1
26	6	C2	2
27	6	C3	3
28	6	C4	4
29	6	C5	5
30	6	C6	6
31	7	PLC	1
32	7	RP	2
33	7	CM	3
34	8	PC1	1
35	8	PC2	2
36	8	PC3	3
37	8	PC4	4
\.


--
-- Data for Name: competency_translations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.competency_translations (id, competency_id, language_id, name, description) FROM stdin;
1	1	1	Interpretar situaciones de la vida cotidiana	Proporcionar una representación matemática de situaciones cotidianas mediante conceptos, herramientas y estrategias para analizar la información más relevante.
2	2	1	Resolver situaciones problematizadas	Aplicar técnicas, estrategias y formas de razonamiento para explorar distintas maneras de proceder y asegurar la validez de las soluciones.
3	3	1	Explorar, formular y comprobar conjeturas	Formular y comprobar conjeturas sencillas en situaciones cotidianas, reconociendo el valor del razonamiento y la argumentación.
4	4	1	Utilizar el pensamiento computacional	Organizar datos, descomponer en partes, reconocer patrones e interpretar algoritmos de forma guiada para modelizar situaciones cotidianas.
5	5	1	Reconocer y utilizar conexiones matemáticas	Identificar conexiones entre ideas matemáticas y con otras áreas o la vida cotidiana.
6	6	1	Comunicar y representar ideas matemáticas	Comunicar y representar conceptos, procedimientos y resultados usando lenguaje oral, escrito, gráfico y multimodal.
7	7	1	Desarrollar destrezas personales	Gestionar emociones ante retos matemáticos, fomentando la confianza y aceptando el error como parte del aprendizaje.
8	8	1	Desarrollar destrezas sociales	Participar activamente en equipos de trabajo respetando la diversidad y resolviendo conflictos.
9	9	1	Resolución de problemas	Enfrentar situaciones problemáticas, seleccionar y aplicar estrategias variadas, y evaluar la pertinencia de las soluciones obtenidas.
10	10	1	Comunicación matemática	Expresar ideas matemáticas con claridad usando lenguaje oral, escrito, gráfico y simbólico e interpretar información en diferentes formatos.
11	11	1	Razonamiento y argumentación	Formular conjeturas, justificar procedimientos y resultados, y analizar la validez de afirmaciones matemáticas.
12	12	2	Reconhecer que a matemática é uma ciência humana	Reconhecer que a Matemática é uma ciência humana, fruto das necessidades e preocupações de diferentes culturas.
13	13	2	Desenvolver o raciocínio lógico	Desenvolver o raciocínio lógico, o espírito de investigação e a capacidade de produzir argumentos convincentes.
14	14	2	Compreender as relações entre conceitos matemáticos	Compreender as relações entre conceitos e procedimentos dos diferentes campos da Matemática e de outras áreas do conhecimento.
15	15	2	Fazer observações sistemáticas	Fazer observações sistemáticas de aspectos quantitativos e qualitativos, selecionar informações e elaborar hipóteses.
16	16	2	Utilizar processos e ferramentas matemáticas	Utilizar processos e ferramentas matemáticas, inclusive tecnologias digitais, para modelar e resolver problemas cotidianos.
17	17	1	Resolución de problemas	Enfrentar situaciones problemáticas, seleccionar y aplicar estrategias, y evaluar la pertinencia de las soluciones obtenidas.
18	18	1	Razonamiento matemático	Formular conjeturas, argumentar y justificar procedimientos y resultados, utilizando lenguaje matemático adecuado.
19	19	1	Comunicación matemática	Expresar ideas matemáticas en forma oral y escrita, interpretar información en diferentes formatos y utilizar vocabulario matemático preciso.
20	20	1	Modelamiento	Representar situaciones de la vida real mediante modelos matemáticos, analizar y comunicar resultados en contexto.
21	21	1	Representación	Crear y usar representaciones para organizar, registrar y comunicar ideas matemáticas.
22	22	1	Razonamiento	Capacidad para argumentar, justificar procedimientos y resultados, formular conjeturas y validar estrategias en la resolución de problemas matemáticos.
23	23	1	Comunicación	Capacidad para expresar ideas matemáticas en lenguaje oral, escrito, gráfico y simbólico, así como interpretar y representar información matemática en diferentes formatos.
24	24	1	Resolución de problemas	Capacidad para identificar, formular y resolver problemas matemáticos de diferentes contextos, seleccionando y aplicando estrategias pertinentes.
25	25	1	Pensamiento matemático	Desarrolla el pensamiento matemático mediante la resolución de problemas, la formulación de conjeturas y la aplicación de estrategias de razonamiento lógico en situaciones cotidianas.
26	26	1	Comunicación matemática	Comunica ideas matemáticas utilizando lenguaje oral, escrito, gráfico y simbólico, para interpretar y representar información.
27	27	1	Modelación matemática	Utiliza modelos matemáticos para representar, analizar y resolver problemas de la vida cotidiana y de otras disciplinas.
28	28	1	Razonamiento lógico y creativo	Emplea el razonamiento lógico y la creatividad para explorar, formular y validar conjeturas matemáticas.
29	29	1	Uso de herramientas tecnológicas	Utiliza herramientas tecnológicas para explorar conceptos matemáticos, simular situaciones y resolver problemas.
30	30	1	Trabajo colaborativo	Participa en equipos de trabajo, respeta las ideas de los demás y contribuye a la construcción colectiva del conocimiento matemático.
31	31	1	Pensamiento lógico y crítico	Desarrolla el pensamiento lógico y crítico para resolver problemas matemáticos, argumentar procedimientos y validar resultados.
32	32	1	Resolución de problemas	Capacidad de identificar, formular y resolver problemas matemáticos en contextos cotidianos, seleccionando estrategias pertinentes.
33	33	1	Comunicación matemática	Expresa ideas matemáticas utilizando lenguaje oral, escrito, gráfico y simbólico, e interpreta información en diferentes formatos.
34	34	1	Resuelve problemas de cantidad	Resolver problemas referidos a relaciones de cantidad, traduciendo cantidades a expresiones numéricas, comunicando su comprensión sobre los números y las operaciones, usando estrategias y procedimientos de estimación y cálculo.
35	35	1	Resuelve problemas de regularidad, equivalencia y cambio	Resolver problemas referidos a relaciones de equivalencia o regularidad, traduciendo relaciones a patrones y ecuaciones, comunicando su comprensión sobre el lenguaje algebraico, usando estrategias para encontrar equivalencias y reglas generales.
36	36	1	Resuelve problemas de forma, movimiento y localización	Resolver problemas referidos a relaciones de forma, movimiento y localización, modelando objetos con formas geométricas y sus transformaciones, comunicando su comprensión sobre las propiedades de las formas, usando estrategias para describir y representar la posición y el movimiento.
37	37	1	Resuelve problemas de gestión de datos e incertidumbre	Resolver problemas referidos a la gestión de datos y la incertidumbre, representando las características de una población, comunicando su comprensión sobre conceptos estadísticos y probabilísticos, usando estrategias para recolectar, procesar y analizar datos.
\.


--
-- Data for Name: content_relations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.content_relations (id, source_type, source_id, target_type, target_id, relation_type, label, sort_order, created_at) FROM stdin;
\.


--
-- Data for Name: content_sense_translations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.content_sense_translations (id, content_sense_id, language_id, name, description) FROM stdin;
1	1	1	Sentido numérico	Conteo, cantidad, operaciones, relaciones, razonamiento proporcional y educación financiera.
2	2	1	Sentido de la medida	Magnitud, medición, estimación y relaciones métricas.
3	3	1	Sentido espacial	Figuras geométricas, localización, movimientos, visualización.
4	4	1	Sentido algebraico	Patrones, relaciones entre variables, modelización y pensamiento computacional.
5	5	1	Sentido estocástico	Razonamiento estadístico, interpretación de datos y probabilidad.
6	6	1	Sentido socioafectivo	Gestión emocional, perseverancia, trabajo en equipo y aceptación del error.
7	7	1	Número y operaciones	Sentido numérico, sistema de numeración decimal, cálculo mental y algorítmico, resolución de problemas con números naturales, fracciones y decimales.
8	8	1	Geometría y medición	Descripción y clasificación de figuras geométricas, instrumentos de medición, perímetros, áreas, volúmenes y ubicación en el espacio.
9	9	1	Estadística y probabilidad	Interpretación y producción de gráficos estadísticos, análisis de datos, situaciones aleatorias y probabilidades simples.
10	10	2	Números	Sistema de numeração, operações, frações, porcentagens e raciocínio proporcional.
11	11	2	Álgebra	Padrões, sequências, relações, equações e pensamento algébrico.
12	12	2	Geometria	Figuras geométricas, localização, transformações e propriedades.
13	13	2	Grandezas e Medidas	Comprimento, massa, capacidade, tempo, sistema monetário e medição.
14	14	2	Probabilidade e Estatística	Coleta de dados, gráficos, interpretação e probabilidade.
15	15	1	Números y operaciones	Comprensión de números y operaciones aritméticas básicas, sentido numérico y cálculo exacto y aproximado.
16	16	1	Patrones y álgebra	Identificación y representación de patrones y regularidades, desarrollo del pensamiento algebraico y capacidad de generalizar.
17	17	1	Geometría	Propiedades de figuras geométricas, visualización espacial y capacidad de representar y transformar figuras.
18	18	1	Medición	Atributos medibles de los objetos, uso de unidades de medida y desarrollo de la capacidad de estimar y medir.
19	19	1	Datos y probabilidades	Recolección, organización y representación de datos, interpretación de gráficos y razonamiento probabilístico.
20	20	1	Pensamiento numérico y sistemas numéricos	Comprensión y uso de números, operaciones y relaciones numéricas. Incluye conteo, valor posicional, operaciones básicas, fracciones, decimales y porcentajes.
21	21	1	Pensamiento espacial y sistemas geométricos	Comprensión de figuras geométricas, ubicación espacial, movimientos, perímetro, área y volumen.
22	22	1	Pensamiento métrico y sistemas de medidas	Comprensión y uso de unidades de medida, estimación, conversión y sistemas de medición.
23	23	1	Pensamiento aleatorio y sistemas de datos	Comprensión de datos, gráficos, probabilidad y estadística básica.
24	24	1	Pensamiento variacional y sistemas algebraicos	Comprensión de patrones, relaciones, secuencias y pensamiento algebraico temprano.
25	25	1	Números y operaciones	Conteo, lectura y escritura de números, valor posicional, operaciones básicas, fracciones, decimales y porcentajes.
26	26	1	Forma, espacio y medida	Figuras geométricas, ubicación espacial, perímetro, área, volumen, unidades de medida convencionales y no convencionales.
27	27	1	Análisis de datos	Recogida y organización de datos, gráficas, interpretación de información, probabilidad.
28	28	1	Álgebra y funciones	Comprensión de patrones numéricos y geométricos, relaciones de equivalencia y cambio, desarrollo del pensamiento algebraico temprano.
29	29	1	Números y operaciones	Comprensión del sistema de numeración decimal, operaciones con números naturales, fracciones, decimales y porcentajes.
30	30	1	Geometría y medida	Descripción y clasificación de figuras geométricas, cálculo de perímetros, áreas y volúmenes, uso de instrumentos de medición.
31	31	1	Estadística y probabilidad	Recolección, organización e interpretación de datos, producción de gráficos estadísticos, reconocimiento de situaciones aleatorias.
32	32	1	Número y operaciones	Conteo, lectura y escritura de números, valor posicional, operaciones básicas, fracciones, decimales y porcentajes.
33	33	1	Patrones, álgebra y funciones	Patrones numéricos y geométricos, secuencias, relaciones de equivalencia, lenguaje algebraico.
34	34	1	Geometría y medición	Figuras geométricas planas y espaciales, perímetro, área, volumen, unidades de medida, ubicación espacial.
35	35	1	Estadística y probabilidad	Recogida y organización de datos, tablas, gráficos, interpretación de información, probabilidad.
\.


--
-- Data for Name: content_senses; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.content_senses (id, subject_id, sort_order, curriculum_id) FROM stdin;
1	1	1	1
2	1	2	1
3	1	3	1
4	1	4	1
5	1	5	1
6	1	6	1
7	1	1	2
8	1	2	2
9	1	3	2
10	1	1	3
11	1	2	3
12	1	3	3
13	1	4	3
14	1	5	3
15	1	1	4
16	1	2	4
17	1	3	4
18	1	4	4
19	1	5	4
20	1	1	5
21	1	2	5
22	1	3	5
23	1	4	5
24	1	5	5
25	1	1	6
26	1	2	6
27	1	3	6
28	1	1	7
29	1	2	7
30	1	3	7
31	1	4	7
32	1	1	8
33	1	2	8
34	1	3	8
35	1	4	8
\.


--
-- Data for Name: content_subtopic_translations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.content_subtopic_translations (id, content_subtopic_id, language_id, name, description) FROM stdin;
1	1	1	Sumas con llevadas	Algoritmo de suma con reagrupación.
2	2	1	Restas con llevadas	Algoritmo de resta con reagrupación.
3	3	1	Divisiones de dos cifras	Algoritmo de división por una y dos cifras.
4	4	1	Operaciones combinadas	Prioridad de operaciones y paréntesis.
5	5	1	Tabla del 2 al 5	Construcción y memorización.
6	6	1	Tabla del 6 al 9	Estrategias de cálculo.
7	7	1	Multiplicar por dos cifras	Algoritmo de multiplicación por dos cifras.
8	8	1	Concepto de fracción	Partes de un todo, representación gráfica.
9	9	1	Fracciones equivalentes	Fracciones que representan la misma cantidad.
10	10	1	Comparación de fracciones	Mayor, menor o igual.
11	11	1	Sumar y restar fracciones	Con igual y diferente denominador.
12	12	1	Multiplicar y dividir fracciones	Conceptos básicos y ejercicios.
13	13	1	Números decimales	Décimas, centésimas, milésimas.
14	14	1	Operaciones con decimales	Suma, resta, multiplicación y división.
15	15	1	Porcentajes	Cálculo de porcentajes sencillos, relación con fracciones.
16	16	1	Suma con reagrupamiento	Algoritmo de la suma con reagrupamiento.
17	17	1	Resta con reagrupamiento	Algoritmo de la resta con reagrupamiento.
18	18	1	Tablas del 2 al 5	Construcción y memorización.
19	19	1	Tablas del 6 al 9	Estrategias de cálculo.
20	20	1	División con resto	Algoritmo de la división, verificación del resultado.
21	21	1	Concepto de fracción	Partes de un todo, representación gráfica.
22	22	1	Fracciones equivalentes	Fracciones que representan la misma cantidad.
23	23	1	Comparación de fracciones	Mayor, menor o igual.
24	24	1	Décimas y centésimas	Valor posicional de los decimales.
25	25	1	Operaciones con decimales	Suma, resta, multiplicación y división.
26	26	2	Adição com reagrupamento	Algoritmo da adição com reagrupamento.
27	27	2	Subtração com reagrupamento	Algoritmo da subtração com reagrupamento.
28	28	2	Tabuada	Construção e memorização das tabuadas de multiplicação.
29	29	2	Adição de frações	Adição de frações com denominadores iguais e diferentes.
30	30	2	Subtração de frações	Subtração de frações com denominadores iguais e diferentes.
31	31	2	Multiplicação de frações	Multiplicação de frações por números naturais e entre frações.
32	32	2	Décimos, centésimos e milésimos	Representação e valor posicional dos números decimais.
33	33	2	Adição e subtração com decimais	Operações com números decimais.
34	34	2	Multiplicação e divisão com decimais	Operações com números decimais.
35	35	2	Planificação do cubo	Identificação e construção da planificação do cubo.
36	36	2	Planificação de prismas	Planificação de prismas retangulares e triangulares.
37	37	2	Planificação de pirâmides	Planificação de pirâmides de base quadrada e triangular.
38	38	1	Suma con reagrupamiento	Algoritmo de la suma con reagrupamiento.
39	39	1	Resta con reagrupamiento	Algoritmo de la resta con reagrupamiento.
40	40	1	Tablas del 2 al 5	Construcción y memorización.
41	41	1	Tablas del 6 al 9	Estrategias de cálculo.
42	42	1	Problemas de multiplicación	Aplicación en situaciones cotidianas.
43	43	1	Concepto de fracción	Partes de un todo, representación gráfica.
44	44	1	Fracciones equivalentes	Fracciones que representan la misma cantidad.
45	45	1	Comparación de fracciones	Mayor, menor o igual.
46	46	1	Décimas, centésimas y milésimas	Valor posicional de los decimales.
47	47	1	Operaciones con decimales	Suma, resta, multiplicación y división.
48	48	1	Regla de tres simple	Proporcionalidad directa, cálculo de valores desconocidos.
49	49	1	Tablas de proporcionalidad	Identificación de relaciones proporcionales en tablas.
50	50	1	Suma con reserva	Algoritmo de la suma con reagrupamiento.
51	51	1	Resta con reserva	Algoritmo de la resta con reagrupamiento.
52	52	1	Tablas del 2 al 5	Construcción y memorización.
53	53	1	Tablas del 6 al 9	Estrategias de cálculo.
54	54	1	Problemas de multiplicación	Aplicación en situaciones cotidianas.
55	55	1	Concepto de fracción	Partes de un todo, representación gráfica.
56	56	1	Fracciones equivalentes	Fracciones que representan la misma cantidad.
57	57	1	Comparación de fracciones	Mayor, menor o igual.
58	58	1	Décimas, centésimas y milésimas	Valor posicional de los decimales.
59	59	1	Operaciones con decimales	Suma, resta, multiplicación y división.
60	60	1	Regla de tres simple	Proporcionalidad directa, cálculo de valores desconocidos.
61	61	1	Tablas de proporcionalidad	Identificación de relaciones proporcionales en tablas.
62	62	1	Tablas del 2 al 5	Construcción y memorización.
63	63	1	Tablas del 6 al 9	Estrategias de cálculo.
64	64	1	Problemas de multiplicación	Aplicación en situaciones cotidianas.
65	65	1	Concepto de fracción	Partes de un todo, representación gráfica.
66	66	1	Fracciones equivalentes	Fracciones que representan la misma cantidad.
67	67	1	Comparación de fracciones	Mayor, menor o igual.
68	68	1	Longitud	Unidades, instrumentos, estimación.
69	69	1	Masa	Unidades, balanzas, estimación.
70	70	1	Capacidad	Unidades, instrumentos, estimación.
71	71	1	Tiempo	Calendario, horas, minutos.
72	72	1	Sistema monetario	Pesos mexicanos, compras, cambio.
73	73	1	Eventos aleatorios	Identificación de situaciones donde interviene el azar.
74	74	1	Predicciones	Realización de predicciones basadas en la probabilidad.
75	75	1	Regla de tres simple	Proporcionalidad directa, cálculo de valores desconocidos.
76	76	1	Porcentajes	Cálculo de porcentajes, problemas de tanto por ciento.
77	77	1	Escalas	Interpretación de escalas en mapas y planos.
78	78	1	Volumen de prismas	Cálculo de volumen mediante fórmulas y conteo de unidades cúbicas.
79	79	1	Unidades de capacidad	Relación entre litros, mililitros y volumen.
80	80	1	Suma con reagrupamiento	Algoritmo con reagrupamiento.
81	81	1	Resta con reagrupamiento	Algoritmo con reagrupamiento.
82	82	1	Tablas del 2 al 5	Construcción y memorización.
83	83	1	Tablas del 6 al 9	Estrategias de cálculo.
84	84	1	Concepto de fracción	Partes de un todo, representación gráfica.
85	85	1	Fracciones equivalentes	Fracciones que representan la misma cantidad.
86	86	1	Comparación de fracciones	Mayor, menor o igual.
87	87	1	Décimas y centésimas	Valor posicional de los decimales.
88	88	1	Operaciones con decimales	Suma, resta, multiplicación y división.
89	89	1	Suma con reagrupamiento	Algoritmo con reagrupamiento.
90	90	1	Resta con reagrupamiento	Algoritmo con reagrupamiento.
91	91	1	Tablas del 2 al 5	Construcción y memorización.
92	92	1	Tablas del 6 al 9	Estrategias de cálculo.
93	93	1	Concepto de fracción	Partes de un todo, representación gráfica.
94	94	1	Fracciones equivalentes	Fracciones que representan la misma cantidad.
95	95	1	Comparación de fracciones	Mayor, menor o igual.
96	96	1	Décimas y centésimas	Valor posicional de los decimales.
97	97	1	Operaciones con decimales	Suma, resta, multiplicación y división.
\.


--
-- Data for Name: content_subtopics; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.content_subtopics (id, content_topic_id, sort_order) FROM stdin;
1	2	1
2	2	2
3	2	3
4	2	4
5	3	1
6	3	2
7	3	3
8	4	1
9	4	2
10	4	3
11	4	4
12	4	5
13	5	1
14	5	2
15	5	3
16	31	1
17	31	2
18	32	1
19	32	2
20	32	3
21	33	1
22	33	2
23	33	3
24	34	1
25	34	2
26	46	1
27	46	2
28	46	3
29	47	1
30	47	2
31	47	3
32	48	1
33	48	2
34	48	3
35	57	1
36	57	2
37	57	3
38	72	1
39	72	2
40	73	1
41	73	2
42	73	3
43	74	1
44	74	2
45	74	3
46	75	1
47	75	2
48	77	1
49	77	2
50	96	1
51	96	2
52	97	1
53	97	2
54	97	3
55	98	1
56	98	2
57	98	3
58	99	1
59	99	2
60	116	1
61	116	2
62	140	1
63	140	2
64	140	3
65	141	1
66	141	2
67	141	3
68	147	1
69	147	2
70	147	3
71	147	4
72	147	5
73	152	1
74	152	2
75	162	1
76	162	2
77	162	3
78	163	1
79	163	2
80	171	1
81	171	2
82	172	1
83	172	2
84	173	1
85	173	2
86	173	3
87	174	1
88	174	2
89	196	1
90	196	2
91	197	1
92	197	2
93	198	1
94	198	2
95	198	3
96	199	1
97	199	2
\.


--
-- Data for Name: content_topic_translations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.content_topic_translations (id, content_topic_id, language_id, name, description) FROM stdin;
1	1	1	Números naturales	Conteo, valor posicional, comparación y ordenación hasta 9.999.
2	2	1	Operaciones básicas	Suma, resta, multiplicación y división con números naturales.
3	3	1	Tablas de multiplicar	Construcción y memorización de las tablas de multiplicar.
4	4	1	Fracciones	Concepto, representación, comparación y operaciones básicas.
5	5	1	Decimales y porcentajes	Números decimales hasta milésimas, porcentajes sencillos.
6	6	1	Educación financiera	Euros y céntimos, ahorro, gasto, valor y precio.
7	7	1	Razonamiento proporcional	Situaciones proporcionales, porcentajes, escalas y regla de tres.
8	8	1	Longitud	Unidades, instrumentos, estimación y conversión.
9	9	1	Masa	Unidades, balanzas, estimación y conversión.
10	10	1	Capacidad	Unidades, instrumentos, estimación y conversión.
11	11	1	Tiempo	Calendario, horas, minutos, duración.
12	12	1	Ángulos	Medida con transportador, clasificación.
13	13	1	Superficie y volumen	Cálculo de superficies y volúmenes con unidades convencionales.
14	14	1	Figuras planas	Polígonos, círculo, clasificación, elementos.
15	15	1	Cuerpos geométricos	Prismas, pirámides, cubos, esferas.
16	16	1	Perímetro y área	Cálculo de perímetros y áreas de figuras planas.
17	17	1	Localización y coordenadas	Sistemas de referencia, planos, mapas y coordenadas.
18	18	1	Semejanza y escalas	Identificación de figuras semejantes y aplicación de escalas en planos y mapas.
19	19	1	Patrones y secuencias	Identificación y continuación de patrones numéricos y geométricos.
20	20	1	Relaciones y variables	Relaciones de proporcionalidad y dependencia entre magnitudes.
21	21	1	Lenguaje algebraico	Uso de letras y símbolos para representar cantidades desconocidas.
22	22	1	Pensamiento computacional	Algoritmos, descomposición de problemas y secuencias lógicas.
23	23	1	Recogida de datos	Organización de datos en tablas y diagramas.
24	24	1	Gráficos estadísticos	Lectura e interpretación de gráficos de barras, pictogramas y diagramas de sectores.
25	25	1	Probabilidad	Experimentos aleatorios, espacio muestral, probabilidad simple.
26	26	1	Análisis crítico de datos	Interpretación crítica de gráficos estadísticos y detección de sesgos.
27	27	1	Emociones y actitudes	Perseverancia, confianza, gestión del error.
28	28	1	Trabajo cooperativo	Respeto, colaboración, comunicación.
29	29	1	Inclusión y diversidad	Respeto, gestión de conflictos y aceptación de la diversidad en el aula.
30	30	1	Números naturales	Lectura, escritura, comparación y ordenación. Valor posicional.
31	31	1	Adición y sustracción	Algoritmos, cálculo mental, problemas de cambio, combinación e igualación.
32	32	1	Multiplicación y división	Tablas de multiplicar, algoritmos, problemas de reparto, agrupamiento y comparación.
33	33	1	Fracciones	Concepto, representación, equivalencia, comparación, operaciones básicas.
34	34	1	Números decimales	Décimas, centésimas, milésimas, representación, comparación, operaciones básicas.
35	35	1	Porcentajes	Concepto de porcentaje, relación con fracciones y decimales, problemas cotidianos.
36	36	1	Figuras geométricas	Polígonos, círculo, clasificación, elementos (lados, vértices, ángulos).
37	37	1	Cuerpos geométricos	Prismas, pirámides, cubos, esferas, cilindros, conos.
38	38	1	Perímetro y área	Cálculo de perímetros y áreas en figuras planas.
39	39	1	Volumen	Cálculo de volumen de prismas y cubos.
40	40	1	Medición	Longitud, masa, capacidad, tiempo, sistema monetario, conversión de unidades.
41	41	1	Ubicación espacial	Coordenadas, planos, mapas, puntos cardinales, direcciones.
42	42	1	Recogida de datos	Encuestas, tablas de frecuencia, organización de información.
43	43	1	Gráficas estadísticas	Gráficas de barras, pictogramas, diagramas de puntos, gráficas circulares.
44	44	1	Probabilidad	Eventos aleatorios, situaciones de azar, predicciones, probabilidad simple.
45	45	2	Sistema de numeração decimal	Leitura, escrita, comparação e ordenação de números naturais. Valor posicional.
46	46	2	Operações	Adição, subtração, multiplicação e divisão. Algoritmos, cálculo mental e problemas.
47	47	2	Frações	Conceito, representação, equivalência, comparação e operações básicas.
48	48	2	Números decimais	Décimos, centésimos, milésimos, representação e comparação.
49	49	2	Porcentagem	Conceito de porcentagem, relação com frações e decimais, problemas cotidianos.
50	50	2	Padrões e sequências	Identificação e continuação de padrões numéricos e geométricos.
51	51	2	Equações e igualdades	Relações de equivalência, equações simples.
52	52	2	Figuras geométricas planas	Polígonos, círculo, classificação, elementos (lados, vértices, ângulos).
53	53	2	Figuras geométricas espaciais	Prismas, pirâmides, cubos, esferas, cilindros, cones.
54	54	2	Localização e movimentos	Coordenadas, planos, mapas, pontos cardinais.
55	55	2	Transformações geométricas	Reflexão, rotação e translação de figuras.
56	56	2	Ângulos	Identificação, classificação e medição de ângulos.
57	57	2	Planificação de sólidos	Planificação de prismas, pirâmides e outros sólidos geométricos.
58	58	2	Comprimento	Unidades de comprimento, estimativa, medição e conversão.
59	59	2	Massa	Unidades de massa, balança, estimativa e conversão.
60	60	2	Capacidade	Unidades de capacidade, instrumentos, estimativa e conversão.
61	61	2	Tempo	Calendário, horas, minutos, duração e conversão.
62	62	2	Sistema monetário	Reais e centavos, troco, compra e venda.
63	63	2	Área	Cálculo de área de figuras planas usando unidades quadradas e fórmulas básicas.
64	64	2	Perímetro	Cálculo de perímetro de figuras planas.
65	65	2	Coleta e organização de dados	Pesquisas, tabelas de frequência, organização de informações.
66	66	2	Gráficos estatísticos	Gráficos de barras, pictogramas, diagramas de pontos.
67	67	2	Média aritmética	Cálculo e interpretação da média aritmética.
68	68	2	Probabilidade	Eventos aleatórios, espaço amostral, probabilidade simples.
69	69	2	Gráficos de setores	Interpretação e elaboração de gráficos circulares.
70	70	1	Números naturales	Lectura, escritura, comparación y ordenación de números naturales.
71	71	1	Valor posicional	Unidades, decenas, centenas, millares.
72	72	1	Adición y sustracción	Algoritmos, cálculo mental, problemas de cambio y combinación.
73	73	1	Multiplicación y división	Tablas de multiplicar, algoritmos, problemas de reparto y agrupamiento.
74	74	1	Fracciones	Concepto, representación, equivalencia, comparación, operaciones.
75	75	1	Números decimales	Décimas, centésimas, milésimas, operaciones.
76	76	1	Porcentajes	Concepto de porcentaje, problemas de tanto por ciento.
77	77	1	Proporcionalidad y razones	Razones, proporciones, regla de tres, escalas.
78	78	1	Patrones y secuencias	Patrones numéricos y geométricos, continuación de secuencias.
79	79	1	Ecuaciones e igualdades	Relaciones de equivalencia, ecuaciones simples, balanceo.
80	80	1	Figuras geométricas planas	Polígonos, círculo, clasificación, elementos.
81	81	1	Cuerpos geométricos	Prismas, pirámides, cubos, esferas, cilindros, conos.
82	82	1	Transformaciones geométricas	Reflexión, rotación y traslación de figuras.
83	83	1	Simetría	Ejes de simetría, figuras simétricas.
84	84	1	Longitud	Unidades convencionales y no convencionales, estimación y conversión.
85	85	1	Masa	Unidades, balanza, estimación y conversión.
86	86	1	Capacidad	Unidades, instrumentos, estimación y conversión.
87	87	1	Tiempo	Calendario, horas, minutos, duración y conversión.
88	88	1	Área	Cálculo de área de figuras planas mediante fórmulas básicas.
89	89	1	Perímetro	Cálculo de perímetro de figuras planas.
90	90	1	Volumen	Cálculo de volumen de prismas y cubos.
91	91	1	Recolección de datos	Encuestas, tablas, organización de información.
92	92	1	Gráficos estadísticos	Gráficos de barras, pictogramas, gráficos circulares.
93	93	1	Probabilidad	Eventos aleatorios, predicciones, juegos de azar.
94	94	1	Números naturales	Lectura, escritura, comparación y ordenación de números naturales.
95	95	1	Sistema de numeración decimal	Valor posicional, composición y descomposición de números.
96	96	1	Adición y sustracción	Algoritmos, cálculo mental, propiedades, problemas.
97	97	1	Multiplicación y división	Tablas de multiplicar, algoritmos, problemas de reparto y agrupamiento.
98	98	1	Fracciones	Concepto, representación, equivalencia, comparación.
99	99	1	Números decimales	Décimas, centésimas, milésimas, operaciones básicas.
100	100	1	Porcentajes	Concepto de porcentaje, relación con fracciones y decimales.
101	101	1	Figuras geométricas planas	Polígonos, círculo, clasificación, elementos (lados, vértices, ángulos).
102	102	1	Cuerpos geométricos	Prismas, pirámides, cubos, esferas, cilindros.
103	103	1	Ubicación espacial	Coordenadas, planos, mapas, puntos cardinales.
104	104	1	Perímetro y área	Cálculo de perímetros y áreas en figuras planas.
105	105	1	Simetría y transformaciones	Ejes de simetría, reflexión, traslación, rotación.
106	106	1	Longitud	Unidades de medida (cm, m, km), instrumentos, estimación, conversión.
107	107	1	Masa	Unidades (g, kg), balanzas, estimación, conversión.
108	108	1	Capacidad	Unidades (ml, l), instrumentos, estimación, conversión.
109	109	1	Tiempo	Calendario, horas, minutos, segundos, duración.
110	110	1	Sistema monetario	Peso colombiano, billetes y monedas, compras, cambio.
111	111	1	Recogida de datos	Encuestas, tablas de frecuencia, organización de información.
112	112	1	Gráficas estadísticas	Gráficas de barras, pictogramas, diagramas de puntos.
113	113	1	Probabilidad	Eventos aleatorios, situaciones de azar, predicciones.
114	114	1	Patrones y secuencias	Patrones numéricos y geométricos, regularidades, series.
115	115	1	Relaciones y funciones	Tablas de valores, correspondencia entre variables.
116	116	1	Proporcionalidad	Relaciones de proporcionalidad directa, regla de tres.
117	117	1	Conteo hasta 100 (1º)	Cuenta hasta 100 de forma ascendente y descendente, identifica regularidades en la serie numérica.
118	118	1	Composición de números (1º)	Comprende la composición y descomposición de números hasta 20 como suma de sus dígitos.
119	119	1	Ubicación espacial (1º)	Describe y representa la posición de objetos en el espacio utilizando referentes espaciales.
120	120	1	Medición no convencional (1º)	Mide longitudes utilizando unidades no convencionales (pasos, palmos) y establece comparaciones.
121	121	1	Números hasta 1.000 (2º)	Lee, escribe, compara y ordena números hasta 1.000, comprendiendo el valor posicional.
122	122	1	Suma y resta con reserva (2º)	Resuelve problemas de suma y resta con números hasta 1.000 utilizando diferentes estrategias.
123	123	1	Figuras geométricas (2º)	Identifica, clasifica y describe figuras geométricas planas (círculo, cuadrado, triángulo, rectángulo).
124	124	1	Medidas de longitud (2º)	Utiliza unidades convencionales (cm, m) para medir longitudes.
125	125	1	Números hasta 10.000 (3º)	Lee, escribe, compara y ordena números hasta 10.000, comprendiendo el valor posicional.
126	126	1	Multiplicación y tablas (3º)	Comprende el significado de la multiplicación y utiliza las tablas de multiplicar hasta 10.
127	127	1	Perímetro (3º)	Calcula el perímetro de figuras planas a partir de la medición de sus lados.
128	128	1	Gráficas de barras (3º)	Interpreta y elabora gráficas de barras a partir de datos recolectados.
129	129	1	Números hasta 100.000 (4º)	Lee, escribe, compara y ordena números hasta 100.000, comprendiendo el valor posicional.
130	130	1	División (4º)	Comprende el significado de la división y la utiliza para resolver problemas de reparto y partición.
131	131	1	Fracciones (4º)	Comprende el concepto de fracción, representa fracciones y establece equivalencias entre fracciones.
132	132	1	Área (4º)	Calcula el área de figuras planas mediante conteo de unidades cuadradas y fórmulas básicas.
133	133	1	Números decimales (5º)	Lee, escribe, compara y ordena números decimales hasta milésimas, comprendiendo su valor posicional.
134	134	1	Porcentajes (5º)	Comprende el concepto de porcentaje y lo utiliza para resolver problemas en contextos cotidianos.
135	135	1	Proporcionalidad (5º)	Resuelve problemas de proporcionalidad directa utilizando la regla de tres y tablas de valores.
136	136	1	Media aritmética (5º)	Calcula e interpreta la media aritmética de un conjunto de datos.
137	137	1	Números naturales	Lectura, escritura, comparación y ordenación de números naturales.
138	138	1	Valor posicional	Unidades, decenas, centenas, millares.
139	139	1	Suma y resta	Algoritmos, problemas de cambio y combinación.
140	140	1	Multiplicación y división	Tablas de multiplicar, problemas de reparto y agrupamiento.
141	141	1	Fracciones	Concepto, representación, equivalencia, comparación.
142	142	1	Números decimales	Décimas, centésimas, milésimas, operaciones.
143	143	1	Porcentajes	Cálculo de porcentajes, problemas de tanto por ciento.
144	144	1	Figuras geométricas	Polígonos, círculos, clasificación, elementos.
145	145	1	Cuerpos geométricos	Prismas, pirámides, cubos, esferas.
146	146	1	Perímetro y área	Cálculo en figuras planas.
147	147	1	Medición	Longitud, masa, capacidad, tiempo, sistema monetario.
148	148	1	Ubicación espacial	Coordenadas, planos, mapas.
149	149	1	Simetría y transformaciones	Ejes de simetría, traslaciones, giros.
150	150	1	Recogida de datos	Encuestas, tablas, organización de información.
151	151	1	Gráficas estadísticas	Gráficas de barras, pictogramas, gráficas circulares.
152	152	1	Probabilidad	Eventos aleatorios, predicciones, juegos de azar.
153	153	1	Conteo y números hasta 100	Conteo, lectura y escritura de números hasta 100, comparación y ordenación.
154	154	1	Problemas de suma y resta	Problemas de cambio, combinación e igualación con números hasta 100.
155	155	1	Ubicación en el espacio	Posiciones relativas, direcciones, trayectos y planos sencillos.
156	156	1	Medición no convencional	Estimación y medición con unidades no convencionales (pasos, palmos, etc.).
157	157	1	Números hasta 10,000	Lectura, escritura, valor posicional, comparación y ordenación.
158	158	1	Multiplicación y división (Fase 4)	Algoritmos, problemas de reparto y agrupamiento, regularidades.
159	159	1	Perímetro y área (Fase 4)	Cálculo de perímetros y áreas en figuras planas.
160	160	1	Gráficas de barras	Interpretación y elaboración de gráficas de barras y pictogramas.
161	161	1	Números hasta 1,000,000	Lectura, escritura, valor posicional, comparación y ordenación.
162	162	1	Proporcionalidad	Relaciones de proporcionalidad directa, regla de tres, escalas.
163	163	1	Volumen y capacidad	Cálculo de volumen de prismas, relación entre volumen y capacidad.
164	164	1	Probabilidad (Fase 5)	Situaciones aleatorias, predicciones, juegos de azar.
165	165	1	Análisis crítico de datos	Interpretación crítica de gráficas, detección de sesgos y conclusiones.
166	166	1	Patrones numéricos	Secuencias numéricas, regularidades, series ascendentes y descendentes.
167	167	1	Patrones geométricos	Secuencias de figuras, regularidades en patrones visuales.
168	168	1	Relaciones de equivalencia	Igualdades, ecuaciones simples, balanceo.
169	169	1	Números naturales	Lectura, escritura, comparación y ordenación de números naturales hasta 1.000.000.
170	170	1	Sistema de numeración decimal	Valor posicional, composición y descomposición de números.
171	171	1	Adición y sustracción	Algoritmos, cálculo mental, estimación, propiedades.
172	172	1	Multiplicación y división	Tablas de multiplicar, algoritmos, propiedades, problemas.
173	173	1	Fracciones	Concepto, representación, equivalencia, comparación, operaciones básicas.
174	174	1	Números decimales	Décimas, centésimas, milésimas, representación, comparación, operaciones.
175	175	1	Porcentajes	Concepto de porcentaje, relación con fracciones y decimales, problemas cotidianos.
176	176	1	Figuras geométricas planas	Polígonos, círculo, clasificación, elementos (lados, vértices, ángulos).
177	177	1	Cuerpos geométricos	Prismas, pirámides, cubos, esferas, cilindros, conos.
178	178	1	Perímetro y área	Cálculo de perímetros y áreas en figuras planas.
179	179	1	Volumen	Cálculo de volumen de prismas y cubos.
180	180	1	Medición	Longitud, masa, capacidad, tiempo, sistema monetario, conversión de unidades.
181	181	1	Recogida de datos	Encuestas, tablas de frecuencia, organización de información.
182	182	1	Gráficas estadísticas	Gráficas de barras, pictogramas, diagramas de puntos.
183	183	1	Probabilidad	Eventos aleatorios, situaciones de azar, predicciones.
184	184	1	Números hasta 100 (2º)	Lee, escribe, compara y ordena números hasta 100. Reconoce unidades y decenas.
185	185	1	Números hasta 1.000 (3º)	Lee, escribe, compara y ordena números hasta 1.000. Comprende centenas.
186	186	1	Tablas de multiplicar (4º)	Comprende y utiliza las tablas de multiplicar hasta 10.
187	187	1	Secuencias numéricas (4º)	Identifica y continúa secuencias numéricas crecientes y decrecientes.
188	188	1	Números hasta 10.000 (5º)	Lee, escribe, compara y ordena números hasta 10.000.
189	189	1	Fracciones (5º)	Reconoce y representa fracciones, compara fracciones con igual denominador.
190	190	1	Números decimales (6º)	Lee, escribe, compara y ordena números decimales hasta centésimas.
191	191	1	Perímetro y área (6º)	Calcula perímetros y áreas de cuadrados, rectángulos y triángulos.
192	192	1	Porcentajes (7º)	Calcula porcentajes en situaciones de compra, descuento y aumentos.
193	193	1	Gráficos estadísticos (7º)	Interpreta y elabora gráficos de barras, pictogramas y diagramas de puntos.
194	194	1	Números naturales	Lectura, escritura, comparación y ordenación de números naturales hasta 1.000.000.
195	195	1	Valor posicional	Unidades, decenas, centenas, millares, millones.
196	196	1	Adición y sustracción	Algoritmos, cálculo mental, problemas de cambio, combinación e igualación.
197	197	1	Multiplicación y división	Tablas de multiplicar, algoritmos, problemas de reparto, agrupamiento y comparación.
198	198	1	Fracciones	Concepto, representación gráfica, equivalencia, comparación, operaciones básicas.
199	199	1	Números decimales	Décimas, centésimas, milésimas, representación, comparación, operaciones.
200	200	1	Porcentajes	Concepto de porcentaje, relación con fracciones y decimales, problemas cotidianos.
201	201	1	Patrones numéricos	Secuencias numéricas, series, regularidades, progresiones.
202	202	1	Patrones geométricos	Secuencias de figuras, regularidades en patrones visuales.
203	203	1	Ecuaciones e igualdades	Relaciones de equivalencia, ecuaciones simples, balanceo.
204	204	1	Figuras geométricas planas	Polígonos, círculo, clasificación, elementos (lados, vértices, ángulos).
205	205	1	Cuerpos geométricos	Prismas, pirámides, cubos, esferas, cilindros, conos.
206	206	1	Perímetro y área	Cálculo de perímetros y áreas en figuras planas.
207	207	1	Volumen	Cálculo de volumen de prismas y cubos.
208	208	1	Medición	Longitud, masa, capacidad, tiempo, sistema monetario, conversión de unidades.
209	209	1	Ubicación espacial	Coordenadas, planos, mapas, puntos cardinales, direcciones.
210	210	1	Recogida de datos	Encuestas, tablas de frecuencia, organización de información.
211	211	1	Gráficas estadísticas	Gráficas de barras, pictogramas, diagramas de puntos, gráficas circulares.
212	212	1	Probabilidad	Eventos aleatorios, situaciones de azar, predicciones, probabilidad simple.
213	213	1	Conteo hasta 50 (1º)	Cuenta hasta 50 de forma ascendente y descendente, identifica regularidades en la serie numérica.
214	214	1	Composición y descomposición (1º)	Compone y descompone números hasta 20 en decenas y unidades.
215	215	1	Números hasta 100 (2º)	Lee, escribe, compara y ordena números hasta 100.
216	216	1	Números hasta 1.000 (3º)	Lee, escribe, compara y ordena números hasta 1.000.
217	217	1	Multiplicación (3º)	Comprende el significado de la multiplicación y utiliza las tablas de multiplicar hasta 10.
218	218	1	Números hasta 10.000 (4º)	Lee, escribe, compara y ordena números hasta 10.000.
219	219	1	Fracciones (4º)	Comprende el concepto de fracción, representa fracciones y establece equivalencias.
220	220	1	Números hasta 100.000 (5º)	Lee, escribe, compara y ordena números hasta 100.000.
221	221	1	Números decimales (5º)	Lee, escribe, compara y ordena números decimales hasta centésimas.
222	222	1	Números hasta 1.000.000 (6º)	Lee, escribe, compara y ordena números hasta 1.000.000.
223	223	1	Porcentajes (6º)	Comprende el concepto de porcentaje y lo utiliza para resolver problemas.
\.


--
-- Data for Name: content_topics; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.content_topics (id, content_sense_id, sort_order) FROM stdin;
1	1	1
2	1	2
3	1	3
4	1	4
5	1	5
6	1	6
7	1	7
8	2	1
9	2	2
10	2	3
11	2	4
12	2	5
13	2	6
14	3	1
15	3	2
16	3	3
17	3	4
18	3	5
19	4	1
20	4	2
21	4	3
22	4	4
23	5	1
24	5	2
25	5	3
26	5	4
27	6	1
28	6	2
29	6	3
30	7	1
31	7	2
32	7	3
33	7	4
34	7	5
35	7	6
36	8	1
37	8	2
38	8	3
39	8	4
40	8	5
41	8	6
42	9	1
43	9	2
44	9	3
45	10	1
46	10	2
47	10	3
48	10	4
49	10	5
50	11	1
51	11	2
52	12	1
53	12	2
54	12	3
55	12	4
56	12	5
57	12	6
58	13	1
59	13	2
60	13	3
61	13	4
62	13	5
63	13	6
64	13	7
65	14	1
66	14	2
67	14	3
68	14	4
69	14	5
70	15	1
71	15	2
72	15	3
73	15	4
74	15	5
75	15	6
76	15	7
77	15	8
78	16	1
79	16	2
80	17	1
81	17	2
82	17	3
83	17	4
84	18	1
85	18	2
86	18	3
87	18	4
88	18	5
89	18	6
90	18	7
91	19	1
92	19	2
93	19	3
94	20	1
95	20	2
96	20	3
97	20	4
98	20	5
99	20	6
100	20	7
101	21	1
102	21	2
103	21	3
104	21	4
105	21	5
106	22	1
107	22	2
108	22	3
109	22	4
110	22	5
111	23	1
112	23	2
113	23	3
114	24	1
115	24	2
116	24	3
117	20	8
118	20	9
119	21	6
120	22	6
121	20	10
122	20	11
123	21	7
124	22	7
125	20	12
126	20	13
127	21	8
128	23	4
129	20	14
130	20	15
131	20	16
132	21	9
133	20	17
134	20	18
135	24	4
136	23	5
137	25	1
138	25	2
139	25	3
140	25	4
141	25	5
142	25	6
143	25	7
144	26	1
145	26	2
146	26	3
147	26	4
148	26	5
149	26	6
150	27	1
151	27	2
152	27	3
153	25	8
154	25	9
155	26	7
156	26	8
157	25	10
158	25	11
159	26	9
160	27	4
161	25	12
162	25	13
163	26	10
164	27	5
165	27	6
166	28	1
167	28	2
168	28	3
169	29	1
170	29	2
171	29	3
172	29	4
173	29	5
174	29	6
175	29	7
176	30	1
177	30	2
178	30	3
179	30	4
180	30	5
181	31	1
182	31	2
183	31	3
184	29	8
185	29	9
186	29	10
187	28	4
188	29	11
189	29	12
190	29	13
191	30	6
192	29	14
193	31	4
194	32	1
195	32	2
196	32	3
197	32	4
198	32	5
199	32	6
200	32	7
201	33	1
202	33	2
203	33	3
204	34	1
205	34	2
206	34	3
207	34	4
208	34	5
209	34	6
210	35	1
211	35	2
212	35	3
213	32	8
214	32	9
215	32	10
216	32	11
217	32	12
218	32	13
219	32	14
220	32	15
221	32	16
222	32	17
223	32	18
\.


--
-- Data for Name: countries; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.countries (id, code, created_at) FROM stdin;
1	ES	2026-04-19 22:58:29.890591
2	MX	2026-04-19 22:58:29.890591
3	CO	2026-04-19 22:58:29.890591
4	CL	2026-04-19 22:58:29.890591
5	AR	2026-04-19 22:58:29.890591
6	EC	2026-04-19 22:58:29.890591
7	PE	2026-04-19 22:58:29.890591
8	BR	2026-04-19 22:58:29.890591
\.


--
-- Data for Name: country_translations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.country_translations (id, country_id, language_id, name) FROM stdin;
1	1	1	España
2	2	1	México
3	3	1	Colombia
4	4	1	Chile
5	5	1	Argentina
6	6	1	Ecuador
7	7	1	Perú
8	8	2	Brasil
\.


--
-- Data for Name: curricula; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.curricula (id, country_id, region_id, start_year, end_year, official_url, created_at) FROM stdin;
1	1	\N	2022	\N	\N	2026-04-19 22:58:41.826499
2	5	\N	2012	\N	https://www.argentina.gob.ar/nucleos-de-aprendizaje-prioritarios	2026-04-19 22:58:51.187911
3	8	\N	2017	\N	http://basenacionalcomum.mec.gov.br/	2026-04-19 22:59:12.44356
4	4	\N	2012	\N	https://bibliotecadigital.mineduc.cl/handle/20.500.12365/2342	2026-04-19 22:59:29.031751
5	3	\N	2006	\N	https://www.mineducacion.gov.co/1621/articles-340021_recurso_1.pdf	2026-04-19 22:59:34.372579
6	2	\N	2022	\N	https://www.gob.mx/sep/acciones-y-programas/plan-de-estudios-2022	2026-04-19 22:59:48.794988
7	6	\N	2016	\N	https://educacion.gob.ec/curriculo-educacion-general-basica/	2026-04-19 23:00:01.468629
8	7	\N	2016	\N	http://www.minedu.gob.pe/curriculo/	2026-04-19 23:00:09.213147
\.


--
-- Data for Name: curriculum_translations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.curriculum_translations (id, curriculum_id, language_id, name, description) FROM stdin;
1	1	1	LOMLOE	Currículo de Educación Primaria según Ley Orgánica 3/2020 — Real Decreto 157/2022
2	2	1	Núcleos de Aprendizajes Prioritarios (NAP)	Aprendizajes fundamentales comunes para todo el país en el área de Matemática, acordados en el Consejo Federal de Educación.
3	3	2	BNCC — Base Nacional Comum Curricular	Documento normativo que define o conjunto de aprendizagens essenciais na Educação Básica brasileira.
4	4	1	Bases Curriculares 1° a 6° Básico	Objetivos de Aprendizaje (OA) para la Educación Básica. Decreto Supremo N° 433/2012 — MINEDUC.
5	5	1	Estándares Básicos de Competencias (EBC)	Define los estándares de matemáticas para educación básica en Colombia. Establece los conocimientos y habilidades que los estudiantes deben desarrollar por grupos de grados. Complementado con los DBA (2016).
6	6	1	Plan de Estudios 2022 — Nueva Escuela Mexicana	Marco curricular para la educación básica en México, basado en campos formativos y fases de aprendizaje.
7	7	1	Currículo de Educación General Básica (EGB)	Establece los aprendizajes fundamentales para la Educación General Básica en Ecuador, organizados por subniveles y grados. Actualización 2016.
8	8	1	Currículo Nacional de Educación Básica (CNEB)	Establece los aprendizajes que se espera logren los estudiantes durante su formación básica. Define competencias, capacidades y desempeños por ciclo y grado. Versión 2016, actualizado 2024.
\.


--
-- Data for Name: cycle_translations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cycle_translations (id, cycle_id, language_id, name) FROM stdin;
1	1	1	Primer ciclo
2	2	1	Segundo ciclo
3	3	1	Tercer ciclo
4	4	1	Primer Ciclo
5	5	1	Segundo Ciclo
6	6	1	Fase 3
7	7	1	Fase 4
8	8	1	Fase 5
9	9	1	Básica Elemental
10	10	1	Básica Media
\.


--
-- Data for Name: cycles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cycles (id, educational_level_id, sort_order, curriculum_id) FROM stdin;
1	1	1	1
2	1	2	1
3	1	3	1
4	1	1	2
5	1	2	2
6	1	1	6
7	1	2	6
8	1	3	6
9	1	1	7
10	1	2	7
\.


--
-- Data for Name: directus_access; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_access (id, role, "user", policy, sort) FROM stdin;
a2e6b556-8ecb-4629-b598-f20e74c549e9	\N	\N	abf8a154-5b1c-4a46-ac9c-7300570f4f17	1
e69a8aec-9e02-443b-b4a1-51eada1712ca	1220ab47-861f-4f13-8231-bb28a7541a8c	\N	10591dbd-5cbf-4c4b-9e57-a7ee76f72619	\N
\.


--
-- Data for Name: directus_activity; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_activity (id, action, "user", "timestamp", ip, user_agent, collection, item, origin) FROM stdin;
\.


--
-- Data for Name: directus_collections; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_collections (collection, icon, note, display_template, hidden, singleton, translations, archive_field, archive_app_filter, archive_value, unarchive_value, sort_field, accountability, color, item_duplication_fields, sort, "group", collapse, preview_url, versioning) FROM stdin;
\.


--
-- Data for Name: directus_comments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_comments (id, collection, item, comment, date_created, date_updated, user_created, user_updated) FROM stdin;
\.


--
-- Data for Name: directus_dashboards; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_dashboards (id, name, icon, note, date_created, user_created, color) FROM stdin;
\.


--
-- Data for Name: directus_extensions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_extensions (enabled, id, folder, source, bundle) FROM stdin;
\.


--
-- Data for Name: directus_fields; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_fields (id, collection, field, special, interface, options, display, display_options, readonly, hidden, sort, width, translations, note, conditions, required, "group", validation, validation_message) FROM stdin;
\.


--
-- Data for Name: directus_files; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_files (id, storage, filename_disk, filename_download, title, type, folder, uploaded_by, created_on, modified_by, modified_on, charset, filesize, width, height, duration, embed, description, location, tags, metadata, focal_point_x, focal_point_y, tus_id, tus_data, uploaded_on) FROM stdin;
\.


--
-- Data for Name: directus_flows; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_flows (id, name, icon, color, description, status, trigger, accountability, options, operation, date_created, user_created) FROM stdin;
\.


--
-- Data for Name: directus_folders; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_folders (id, name, parent) FROM stdin;
\.


--
-- Data for Name: directus_migrations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_migrations (version, name, "timestamp") FROM stdin;
20201028A	Remove Collection Foreign Keys	2026-04-17 00:37:21.246128+00
20201029A	Remove System Relations	2026-04-17 00:37:21.253834+00
20201029B	Remove System Collections	2026-04-17 00:37:21.261392+00
20201029C	Remove System Fields	2026-04-17 00:37:21.269173+00
20201105A	Add Cascade System Relations	2026-04-17 00:37:21.303652+00
20201105B	Change Webhook URL Type	2026-04-17 00:37:21.311961+00
20210225A	Add Relations Sort Field	2026-04-17 00:37:21.317168+00
20210304A	Remove Locked Fields	2026-04-17 00:37:21.32059+00
20210312A	Webhooks Collections Text	2026-04-17 00:37:21.326389+00
20210331A	Add Refresh Interval	2026-04-17 00:37:21.329845+00
20210415A	Make Filesize Nullable	2026-04-17 00:37:21.337463+00
20210416A	Add Collections Accountability	2026-04-17 00:37:21.341908+00
20210422A	Remove Files Interface	2026-04-17 00:37:21.344912+00
20210506A	Rename Interfaces	2026-04-17 00:37:21.364212+00
20210510A	Restructure Relations	2026-04-17 00:37:21.380721+00
20210518A	Add Foreign Key Constraints	2026-04-17 00:37:21.386404+00
20210519A	Add System Fk Triggers	2026-04-17 00:37:21.40769+00
20210521A	Add Collections Icon Color	2026-04-17 00:37:21.411038+00
20210525A	Add Insights	2026-04-17 00:37:21.425635+00
20210608A	Add Deep Clone Config	2026-04-17 00:37:21.429434+00
20210626A	Change Filesize Bigint	2026-04-17 00:37:21.439747+00
20210716A	Add Conditions to Fields	2026-04-17 00:37:21.443162+00
20210721A	Add Default Folder	2026-04-17 00:37:21.448576+00
20210802A	Replace Groups	2026-04-17 00:37:21.452872+00
20210803A	Add Required to Fields	2026-04-17 00:37:21.456761+00
20210805A	Update Groups	2026-04-17 00:37:21.461395+00
20210805B	Change Image Metadata Structure	2026-04-17 00:37:21.465232+00
20210811A	Add Geometry Config	2026-04-17 00:37:21.468251+00
20210831A	Remove Limit Column	2026-04-17 00:37:21.472129+00
20210903A	Add Auth Provider	2026-04-17 00:37:21.486016+00
20210907A	Webhooks Collections Not Null	2026-04-17 00:37:21.492608+00
20210910A	Move Module Setup	2026-04-17 00:37:21.496446+00
20210920A	Webhooks URL Not Null	2026-04-17 00:37:21.502737+00
20210924A	Add Collection Organization	2026-04-17 00:37:21.507188+00
20210927A	Replace Fields Group	2026-04-17 00:37:21.514003+00
20210927B	Replace M2M Interface	2026-04-17 00:37:21.516417+00
20210929A	Rename Login Action	2026-04-17 00:37:21.519005+00
20211007A	Update Presets	2026-04-17 00:37:21.525286+00
20211009A	Add Auth Data	2026-04-17 00:37:21.528271+00
20211016A	Add Webhook Headers	2026-04-17 00:37:21.531415+00
20211103A	Set Unique to User Token	2026-04-17 00:37:21.535707+00
20211103B	Update Special Geometry	2026-04-17 00:37:21.538393+00
20211104A	Remove Collections Listing	2026-04-17 00:37:21.541361+00
20211118A	Add Notifications	2026-04-17 00:37:21.552795+00
20211211A	Add Shares	2026-04-17 00:37:21.56772+00
20211230A	Add Project Descriptor	2026-04-17 00:37:21.572016+00
20220303A	Remove Default Project Color	2026-04-17 00:37:21.579269+00
20220308A	Add Bookmark Icon and Color	2026-04-17 00:37:21.58464+00
20220314A	Add Translation Strings	2026-04-17 00:37:21.589168+00
20220322A	Rename Field Typecast Flags	2026-04-17 00:37:21.593574+00
20220323A	Add Field Validation	2026-04-17 00:37:21.596817+00
20220325A	Fix Typecast Flags	2026-04-17 00:37:21.601892+00
20220325B	Add Default Language	2026-04-17 00:37:21.611282+00
20220402A	Remove Default Value Panel Icon	2026-04-17 00:37:21.617555+00
20220429A	Add Flows	2026-04-17 00:37:21.644759+00
20220429B	Add Color to Insights Icon	2026-04-17 00:37:21.648176+00
20220429C	Drop Non Null From IP of Activity	2026-04-17 00:37:21.651324+00
20220429D	Drop Non Null From Sender of Notifications	2026-04-17 00:37:21.654256+00
20220614A	Rename Hook Trigger to Event	2026-04-17 00:37:21.656766+00
20220801A	Update Notifications Timestamp Column	2026-04-17 00:37:21.663631+00
20220802A	Add Custom Aspect Ratios	2026-04-17 00:37:21.666548+00
20220826A	Add Origin to Accountability	2026-04-17 00:37:21.670821+00
20230401A	Update Material Icons	2026-04-17 00:37:21.677623+00
20230525A	Add Preview Settings	2026-04-17 00:37:21.680867+00
20230526A	Migrate Translation Strings	2026-04-17 00:37:21.690147+00
20230721A	Require Shares Fields	2026-04-17 00:37:21.695444+00
20230823A	Add Content Versioning	2026-04-17 00:37:21.712029+00
20230927A	Themes	2026-04-17 00:37:21.725819+00
20231009A	Update CSV Fields to Text	2026-04-17 00:37:21.729684+00
20231009B	Update Panel Options	2026-04-17 00:37:21.732486+00
20231010A	Add Extensions	2026-04-17 00:37:21.737254+00
20231215A	Add Focalpoints	2026-04-17 00:37:21.740471+00
20240122A	Add Report URL Fields	2026-04-17 00:37:21.743622+00
20240204A	Marketplace	2026-04-17 00:37:21.763711+00
20240305A	Change Useragent Type	2026-04-17 00:37:21.77327+00
20240311A	Deprecate Webhooks	2026-04-17 00:37:21.780916+00
20240422A	Public Registration	2026-04-17 00:37:21.785762+00
20240515A	Add Session Window	2026-04-17 00:37:21.790127+00
20240701A	Add Tus Data	2026-04-17 00:37:21.7934+00
20240716A	Update Files Date Fields	2026-04-17 00:37:21.79977+00
20240806A	Permissions Policies	2026-04-17 00:37:21.832102+00
20240817A	Update Icon Fields Length	2026-04-17 00:37:21.853651+00
20240909A	Separate Comments	2026-04-17 00:37:21.862838+00
20240909B	Consolidate Content Versioning	2026-04-17 00:37:21.865873+00
20240924A	Migrate Legacy Comments	2026-04-17 00:37:21.87242+00
20240924B	Populate Versioning Deltas	2026-04-17 00:37:21.876196+00
\.


--
-- Data for Name: directus_notifications; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_notifications (id, "timestamp", status, recipient, sender, subject, message, collection, item) FROM stdin;
\.


--
-- Data for Name: directus_operations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_operations (id, name, key, type, position_x, position_y, options, resolve, reject, flow, date_created, user_created) FROM stdin;
\.


--
-- Data for Name: directus_panels; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_panels (id, dashboard, name, icon, color, show_header, note, type, position_x, position_y, width, height, options, date_created, user_created) FROM stdin;
\.


--
-- Data for Name: directus_permissions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_permissions (id, collection, action, permissions, validation, presets, fields, policy) FROM stdin;
\.


--
-- Data for Name: directus_policies; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_policies (id, name, icon, description, ip_access, enforce_tfa, admin_access, app_access) FROM stdin;
abf8a154-5b1c-4a46-ac9c-7300570f4f17	$t:public_label	public	$t:public_description	\N	f	f	f
10591dbd-5cbf-4c4b-9e57-a7ee76f72619	Administrator	verified	$t:admin_description	\N	f	t	t
\.


--
-- Data for Name: directus_presets; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_presets (id, bookmark, "user", role, collection, search, layout, layout_query, layout_options, refresh_interval, filter, icon, color) FROM stdin;
\.


--
-- Data for Name: directus_relations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_relations (id, many_collection, many_field, one_collection, one_field, one_collection_field, one_allowed_collections, junction_field, sort_field, one_deselect_action) FROM stdin;
\.


--
-- Data for Name: directus_revisions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_revisions (id, activity, collection, item, data, delta, parent, version) FROM stdin;
\.


--
-- Data for Name: directus_roles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_roles (id, name, icon, description, parent) FROM stdin;
1220ab47-861f-4f13-8231-bb28a7541a8c	Administrator	verified	$t:admin_description	\N
\.


--
-- Data for Name: directus_sessions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_sessions (token, "user", expires, ip, user_agent, share, origin, next_token) FROM stdin;
\.


--
-- Data for Name: directus_settings; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_settings (id, project_name, project_url, project_color, project_logo, public_foreground, public_background, public_note, auth_login_attempts, auth_password_policy, storage_asset_transform, storage_asset_presets, custom_css, storage_default_folder, basemaps, mapbox_key, module_bar, project_descriptor, default_language, custom_aspect_ratios, public_favicon, default_appearance, default_theme_light, theme_light_overrides, default_theme_dark, theme_dark_overrides, report_error_url, report_bug_url, report_feature_url, public_registration, public_registration_verify_email, public_registration_role, public_registration_email_filter) FROM stdin;
\.


--
-- Data for Name: directus_shares; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_shares (id, name, collection, item, role, password, user_created, date_created, date_start, date_end, times_used, max_uses) FROM stdin;
\.


--
-- Data for Name: directus_translations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_translations (id, language, key, value) FROM stdin;
\.


--
-- Data for Name: directus_users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_users (id, first_name, last_name, email, password, location, title, description, tags, avatar, language, tfa_secret, status, role, token, last_access, last_page, provider, external_identifier, auth_data, email_notifications, appearance, theme_dark, theme_light, theme_light_overrides, theme_dark_overrides) FROM stdin;
8cd0a704-5524-4d99-a0f0-7c9fc470cdd1	Admin	User	admin@mindsolut.com	$argon2id$v=19$m=65536,t=3,p=4$hA0YH1qF+yAtMr76+MUPPg$w8O53ppKhvEXh6X7yYgd6u3wYK03Y4BoTxJRT8GTnk8	\N	\N	\N	\N	\N	\N	\N	active	1220ab47-861f-4f13-8231-bb28a7541a8c	\N	\N	\N	default	\N	\N	t	\N	\N	\N	\N	\N
\.


--
-- Data for Name: directus_versions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_versions (id, key, name, collection, item, hash, date_created, date_updated, user_created, user_updated, delta) FROM stdin;
\.


--
-- Data for Name: directus_webhooks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.directus_webhooks (id, name, method, url, status, data, actions, collections, headers, was_active_before_deprecation, migrated_flow) FROM stdin;
\.


--
-- Data for Name: downloads; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.downloads (id, user_id, resource_id, download_date) FROM stdin;
\.


--
-- Data for Name: educational_level_translations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.educational_level_translations (id, educational_level_id, language_id, name) FROM stdin;
1	1	1	Educación Primaria
2	2	2	Ensino Fundamental — Anos Iniciais
\.


--
-- Data for Name: educational_levels; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.educational_levels (id, sort_order) FROM stdin;
1	1
2	2
\.


--
-- Data for Name: evaluation_criteria; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.evaluation_criteria (id, competency_id, grade_id, code, sort_order) FROM stdin;
1	1	\N	CE1.1	1
2	1	\N	CE1.2	2
3	1	\N	CE1.3	3
4	2	\N	CE2.1	1
5	2	\N	CE2.2	2
6	3	\N	CE3.1	1
7	3	\N	CE3.2	2
8	4	\N	CE4.1	1
9	4	\N	CE4.2	2
10	5	\N	CE5.1	1
11	5	\N	CE5.2	2
12	6	\N	CE6.1	1
13	6	\N	CE6.2	2
14	7	\N	CE7.1	1
15	7	\N	CE7.2	2
16	8	\N	CE8.1	1
17	8	\N	CE8.2	2
18	9	\N	RP.1	1
19	9	\N	RP.2	2
20	10	\N	CM.1	1
21	10	\N	CM.2	2
22	11	\N	RA.1	1
23	11	\N	RA.2	2
24	17	\N	RP.1	1
25	17	\N	RP.2	2
26	18	\N	RM.1	1
27	18	\N	RM.2	2
28	19	\N	CM.1	1
29	19	\N	CM.2	2
30	20	\N	MO.1	1
31	21	\N	RE.1	1
32	22	\N	RAZ.1	1
33	22	\N	RAZ.2	2
34	22	\N	RAZ.3	3
35	23	\N	COM.1	1
36	23	\N	COM.2	2
37	23	\N	COM.3	3
38	24	\N	RPO.1	1
39	24	\N	RPO.2	2
40	24	\N	RPO.3	3
41	25	\N	C1.1	1
42	25	\N	C1.2	2
43	25	\N	C1.3	3
44	26	\N	C2.1	1
45	26	\N	C2.2	2
46	26	\N	C2.3	3
47	27	\N	C3.1	1
48	27	\N	C3.2	2
49	28	\N	C4.1	1
50	28	\N	C4.2	2
51	28	\N	C4.3	3
52	29	\N	C5.1	1
53	29	\N	C5.2	2
54	30	\N	C6.1	1
55	30	\N	C6.2	2
56	31	\N	PLC.1	1
57	31	\N	PLC.2	2
58	32	\N	RP.1	1
59	32	\N	RP.2	2
60	33	\N	CM.1	1
61	33	\N	CM.2	2
62	34	\N	PC1.1	1
63	34	\N	PC1.2	2
64	34	\N	PC1.3	3
65	35	\N	PC2.1	1
66	35	\N	PC2.2	2
67	35	\N	PC2.3	3
68	36	\N	PC3.1	1
69	36	\N	PC3.2	2
70	36	\N	PC3.3	3
71	37	\N	PC4.1	1
72	37	\N	PC4.2	2
73	37	\N	PC4.3	3
\.


--
-- Data for Name: evaluation_criterion_translations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.evaluation_criterion_translations (id, evaluation_criterion_id, language_id, description) FROM stdin;
1	1	1	Contar, leer, escribir, comparar, ordenar y representar números naturales y fraccionarios en situaciones cotidianas.
2	2	1	Componer y descomponer números de diferentes formas, usando notación adecuada y relacionando distintas representaciones.
3	3	1	Utilizar estrategias y algoritmos de cálculo con las cuatro operaciones básicas, valorando la pertinencia de cada procedimiento.
4	4	1	Seleccionar y utilizar los instrumentos y unidades de medida más adecuados para medir magnitudes en situaciones cotidianas.
5	5	1	Realizar estimaciones y mediciones con la precisión requerida, convirtiendo entre unidades de la misma magnitud.
6	6	1	Identificar, describir y clasificar figuras planas y cuerpos geométricos, analizando sus elementos y propiedades.
7	7	1	Localizar objetos en el espacio usando sistemas de referencia y representaciones gráficas como planos y mapas.
8	8	1	Modelizar situaciones cotidianas utilizando, de forma pautada, principios básicos del pensamiento computacional.
9	9	1	Emplear herramientas tecnológicas adecuadas en la investigación y resolución de problemas.
10	10	1	Utilizar conexiones entre diferentes elementos matemáticos movilizando conocimientos y experiencias propios.
11	11	1	Utilizar las conexiones entre las matemáticas, otras áreas y la vida cotidiana para resolver problemas en contextos no matemáticos.
12	12	1	Interpretar el lenguaje matemático sencillo en la vida cotidiana en diferentes formatos, adquiriendo vocabulario apropiado.
13	13	1	Comunicar en diferentes formatos las conjeturas y procesos matemáticos, utilizando lenguaje matemático adecuado.
14	14	1	Autorregular las emociones propias y reconocer fortalezas y debilidades, desarrollando autoconfianza al abordar retos matemáticos.
15	15	1	Elegir actitudes positivas ante retos matemáticos, valorando el error como una oportunidad de aprendizaje.
16	16	1	Trabajar en equipo activa, respetuosa y responsablemente, mostrando iniciativa y comunicándose de forma efectiva.
17	17	1	Colaborar en el reparto de tareas asumiendo responsabilidades individuales y empleando estrategias de trabajo en equipo.
18	18	1	Interpreta situaciones problemáticas e identifica los datos relevantes para su resolución.
19	19	1	Selecciona y aplica estrategias de resolución variadas, evaluando la pertinencia de los procedimientos utilizados.
20	20	1	Comunica procesos y resultados matemáticos usando el lenguaje más adecuado al contexto (oral, escrito, gráfico, simbólico).
21	21	1	Interpreta información matemática presentada en tablas, gráficos y expresiones simbólicas.
22	22	1	Justifica procedimientos y resultados matemáticos con argumentos válidos y comprensibles.
23	23	1	Formula conjeturas a partir de la observación de regularidades y patrones.
24	24	1	Identifica la información relevante de un problema y selecciona una estrategia adecuada para resolverlo.
25	25	1	Verifica la pertinencia y exactitud de la solución obtenida en el contexto del problema.
26	26	1	Formula conjeturas matemáticas a partir de la observación de patrones y regularidades.
27	27	1	Justifica procedimientos y resultados usando argumentos matemáticos válidos.
28	28	1	Comunica ideas y procesos matemáticos usando lenguaje oral, escrito, gráfico y simbólico apropiado.
29	29	1	Interpreta información matemática presentada en tablas, gráficos y expresiones numéricas.
30	30	1	Representa situaciones de la vida cotidiana mediante modelos matemáticos (ecuaciones, tablas, gráficos).
31	31	1	Selecciona y usa representaciones matemáticas adecuadas para comunicar ideas (diagramas, tablas, gráficos, expresiones simbólicas).
32	32	1	Argumenta y justifica los procedimientos y resultados obtenidos en la resolución de situaciones matemáticas.
33	33	1	Formula conjeturas matemáticas a partir de la observación de patrones y regularidades.
34	34	1	Valida la pertinencia de las estrategias utilizadas en la solución de problemas.
35	35	1	Expresa ideas matemáticas utilizando lenguaje oral, escrito, gráfico y simbólico de manera adecuada.
36	36	1	Interpreta y representa información matemática en diferentes formatos (tablas, gráficas, diagramas, esquemas).
37	37	1	Comprende y utiliza el lenguaje matemático presente en situaciones cotidianas.
38	38	1	Identifica y formula problemas matemáticos en contextos cotidianos y escolares.
39	39	1	Selecciona y aplica estrategias pertinentes para resolver problemas matemáticos.
40	40	1	Verifica la validez y coherencia de las soluciones obtenidas en el contexto del problema.
41	41	1	Resuelve problemas matemáticos utilizando diferentes estrategias y procedimientos.
42	42	1	Formula y comprueba conjeturas matemáticas a partir de la observación de patrones y regularidades.
43	43	1	Aplica el razonamiento lógico en la resolución de situaciones problemáticas.
44	44	1	Explica con claridad los procedimientos y resultados obtenidos en la resolución de problemas.
45	45	1	Representa información matemática en diferentes formatos (tablas, gráficas, esquemas).
46	46	1	Interpreta el lenguaje matemático presente en textos y situaciones cotidianas.
47	47	1	Identifica situaciones de la vida cotidiana que pueden ser representadas mediante modelos matemáticos.
48	48	1	Construye modelos matemáticos sencillos para resolver problemas.
49	49	1	Propone diferentes formas de resolver un mismo problema.
50	50	1	Argumenta la validez de sus conjeturas y estrategias.
51	51	1	Utiliza el error como oportunidad para mejorar sus estrategias.
52	52	1	Emplea calculadoras, software educativo y aplicaciones para explorar conceptos matemáticos.
53	53	1	Utiliza herramientas digitales para representar y analizar datos.
54	54	1	Colabora en equipos de trabajo, respetando las ideas y aportaciones de los demás.
55	55	1	Participa activamente en la construcción colectiva del conocimiento matemático.
56	56	1	Formula conjeturas y argumenta sus ideas matemáticas con razonamiento lógico.
57	57	1	Analiza la validez de sus procedimientos y resultados en la resolución de problemas.
58	58	1	Identifica y formula problemas matemáticos en situaciones cotidianas.
59	59	1	Selecciona y aplica estrategias adecuadas para resolver problemas.
60	60	1	Expresa ideas matemáticas con claridad utilizando lenguaje oral, escrito y gráfico.
61	61	1	Interpreta información matemática presentada en tablas, gráficos y esquemas.
62	62	1	Traduce cantidades a expresiones numéricas (números, operaciones, fracciones, decimales, porcentajes).
63	63	1	Comunica su comprensión sobre los números y las operaciones (valor posicional, relaciones numéricas, propiedades).
64	64	1	Usa estrategias y procedimientos de estimación y cálculo (cálculo mental, algoritmos, estimación).
65	65	1	Traduce relaciones de equivalencia o regularidad a patrones, ecuaciones y expresiones algebraicas.
66	66	1	Comunica su comprensión sobre el lenguaje algebraico (patrones, secuencias, ecuaciones).
67	67	1	Usa estrategias para encontrar equivalencias y reglas generales (tablas, gráficos, secuencias).
68	68	1	Modela objetos con formas geométricas y sus transformaciones (figuras planas, cuerpos geométricos).
69	69	1	Comunica su comprensión sobre las propiedades de las formas (elementos, clasificación, medidas).
70	70	1	Usa estrategias para describir y representar la posición y el movimiento (coordenadas, planos, mapas).
71	71	1	Representa las características de una población mediante variables, tablas y gráficos estadísticos.
72	72	1	Comunica su comprensión sobre conceptos estadísticos y probabilísticos (frecuencia, probabilidad, azar).
73	73	1	Usa estrategias para recolectar, procesar y analizar datos (encuestas, tablas de frecuencia, gráficos).
\.


--
-- Data for Name: exercise_results; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.exercise_results (id, session_id, exercise_order, exercise_data, user_answer, is_correct, time_spent_seconds, feedback_shown, answered_at) FROM stdin;
\.


--
-- Data for Name: exercise_sessions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.exercise_sessions (id, user_id, grade_id, content_topic_id, content_subtopic_id, exercise_type, difficulty_level, total_exercises, correct_answers, incorrect_answers, skipped, started_at, completed_at, duration_seconds, status, created_at) FROM stdin;
\.


--
-- Data for Name: grade_translations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.grade_translations (id, grade_id, language_id, name) FROM stdin;
1	1	1	1º de Primaria
2	2	1	2º de Primaria
3	3	1	3º de Primaria
4	4	1	4º de Primaria
5	5	1	5º de Primaria
6	6	1	6º de Primaria
7	7	1	1º grado
8	8	1	2º grado
9	9	1	3º grado
10	10	1	4º grado
11	11	1	5º grado
12	12	1	6º grado
13	13	2	1º ano
14	14	2	2º ano
15	15	2	3º ano
16	16	2	4º ano
17	17	2	5º ano
18	18	1	1° Básico
19	19	1	2° Básico
20	20	1	3° Básico
21	21	1	4° Básico
22	22	1	5° Básico
23	23	1	6° Básico
24	24	1	1º
25	25	1	2º
26	26	1	3º
27	27	1	4º
28	28	1	5º
29	29	1	1º de Primaria
30	30	1	2º de Primaria
31	31	1	3º de Primaria
32	32	1	4º de Primaria
33	33	1	5º de Primaria
34	34	1	6º de Primaria
35	35	1	2º EGB
36	36	1	3º EGB
37	37	1	4º EGB
38	38	1	5º EGB
39	39	1	6º EGB
40	40	1	7º EGB
41	41	1	1º de Primaria
42	42	1	2º de Primaria
43	43	1	3º de Primaria
44	44	1	4º de Primaria
45	45	1	5º de Primaria
46	46	1	6º de Primaria
\.


--
-- Data for Name: grades; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.grades (id, cycle_id, sort_order) FROM stdin;
1	1	1
2	1	2
3	2	1
4	2	2
5	3	1
6	3	2
7	4	1
8	4	2
9	4	3
10	5	1
11	5	2
12	5	3
13	\N	1
14	\N	2
15	\N	3
16	\N	4
17	\N	5
18	\N	1
19	\N	2
20	\N	3
21	\N	4
22	\N	5
23	\N	6
24	\N	1
25	\N	2
26	\N	3
27	\N	4
28	\N	5
29	6	1
30	6	2
31	7	1
32	7	2
33	8	1
34	8	2
35	9	1
36	9	2
37	9	3
38	10	1
39	10	2
40	10	3
41	\N	1
42	\N	2
43	\N	3
44	\N	4
45	\N	5
46	\N	6
\.


--
-- Data for Name: grading_results; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.grading_results (id, submission_id, exercise_order, exercise_label, detected_answer, correct_answer, is_correct, confidence, error_type, feedback_short, feedback_detailed, ai_response_raw, created_at) FROM stdin;
\.


--
-- Data for Name: grading_submissions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.grading_submissions (id, user_id, resource_id, image_path, image_url, status, failure_reason, total_exercises, correct_count, incorrect_count, score_percentage, user_tier, submitted_at, processed_at, created_at) FROM stdin;
\.


--
-- Data for Name: languages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.languages (id, code, name, is_default) FROM stdin;
1	es	Español	t
2	pt	Portugués	f
3	ca	Catalán	f
4	en	Inglés	f
\.


--
-- Data for Name: plan_pricing; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.plan_pricing (id, plan_id, country_id, currency, price_monthly, price_yearly, stripe_price_id_monthly, stripe_price_id_yearly, is_active, created_at, updated_at) FROM stdin;
1	2	1	EUR	7.99	\N	price_placeholder_ES_monthly	\N	t	2026-04-19 22:58:29.890591	2026-04-19 22:58:29.890591
2	3	1	EUR	\N	69.99	\N	price_placeholder_ES_yearly	t	2026-04-19 22:58:29.890591	2026-04-19 22:58:29.890591
3	2	3	COP	19900.00	\N	price_placeholder_CO_monthly	\N	t	2026-04-19 22:58:29.890591	2026-04-19 22:58:29.890591
4	3	3	COP	\N	169000.00	\N	price_placeholder_CO_yearly	t	2026-04-19 22:58:29.890591	2026-04-19 22:58:29.890591
5	2	2	MXN	149.00	\N	price_placeholder_MX_monthly	\N	t	2026-04-19 22:58:29.890591	2026-04-19 22:58:29.890591
6	3	2	MXN	\N	1290.00	\N	price_placeholder_MX_yearly	t	2026-04-19 22:58:29.890591	2026-04-19 22:58:29.890591
7	2	5	ARS	2900.00	\N	price_placeholder_AR_monthly	\N	t	2026-04-19 22:58:29.890591	2026-04-19 22:58:29.890591
8	3	5	ARS	\N	24900.00	\N	price_placeholder_AR_yearly	t	2026-04-19 22:58:29.890591	2026-04-19 22:58:29.890591
9	2	8	BRL	14.90	\N	price_placeholder_BR_monthly	\N	t	2026-04-19 22:58:29.890591	2026-04-19 22:58:29.890591
10	3	8	BRL	\N	129.90	\N	price_placeholder_BR_yearly	t	2026-04-19 22:58:29.890591	2026-04-19 22:58:29.890591
11	2	4	CLP	9990.00	\N	price_placeholder_CL_monthly	\N	t	2026-04-19 22:58:29.890591	2026-04-19 22:58:29.890591
12	3	4	CLP	\N	89990.00	\N	price_placeholder_CL_yearly	t	2026-04-19 22:58:29.890591	2026-04-19 22:58:29.890591
\.


--
-- Data for Name: qr_redirects; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.qr_redirects (id, short_code, resource_id, target_url, is_active, scan_count, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: region_translations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.region_translations (id, region_id, language_id, name) FROM stdin;
\.


--
-- Data for Name: regions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.regions (id, country_id, created_at) FROM stdin;
\.


--
-- Data for Name: resource_embeddings; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.resource_embeddings (id, resource_id, embedding, model_used, embedding_text, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: resource_taxonomies; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.resource_taxonomies (resource_id, taxonomy_type, taxonomy_id) FROM stdin;
\.


--
-- Data for Name: resource_type_translations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.resource_type_translations (id, resource_type_id, language_id, name) FROM stdin;
1	1	1	Ficha
2	2	1	Examen
3	3	1	Planificación
4	4	1	Situación de aprendizaje
\.


--
-- Data for Name: resource_types; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.resource_types (id) FROM stdin;
1
2
3
4
\.


--
-- Data for Name: resources; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.resources (id, title, description, resource_type_id, file_path, preview_path, is_premium, download_count, created_by, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: search_keywords; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.search_keywords (id, keyword, resource_id, volume, created_at) FROM stdin;
\.


--
-- Data for Name: seo_urls; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.seo_urls (id, resource_id, url_path, meta_title, meta_description, keywords, search_volume, keyword_intent, schema_markup, created_at) FROM stdin;
\.


--
-- Data for Name: subject_translations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.subject_translations (id, subject_id, language_id, name) FROM stdin;
1	1	1	Matemáticas
2	1	2	Matemática
\.


--
-- Data for Name: subjects; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.subjects (id) FROM stdin;
1
\.


--
-- Data for Name: subscription_plans; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.subscription_plans (id, name, price_monthly, price_yearly, max_downloads, features, is_active) FROM stdin;
1	Gratuito	0.00	0.00	5	{"anuncios": true, "recursos_limitados": true}	t
2	Premium Mensual	7.99	\N	\N	{"sin_anuncios": true, "recursos_ilimitados": true, "examenes_personalizados": true}	t
3	Premium Anual	\N	69.99	\N	{"descuento": true, "sin_anuncios": true, "recursos_ilimitados": true, "examenes_personalizados": true}	t
\.


--
-- Data for Name: user_favorites; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_favorites (id, user_id, resource_id, collection_name, personal_note, created_at) FROM stdin;
\.


--
-- Data for Name: user_subscriptions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_subscriptions (id, user_id, plan_id, start_date, end_date, status, created_at) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, email, password_hash, first_name, last_name, default_role, subscription_tier, created_at, updated_at, roles, avatar_url, auth_provider) FROM stdin;
\.


--
-- Name: behavior_events_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.behavior_events_id_seq', 1, false);


--
-- Name: competencies_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.competencies_id_seq', 37, true);


--
-- Name: competency_translations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.competency_translations_id_seq', 37, true);


--
-- Name: content_relations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.content_relations_id_seq', 1, false);


--
-- Name: content_sense_translations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.content_sense_translations_id_seq', 35, true);


--
-- Name: content_senses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.content_senses_id_seq', 35, true);


--
-- Name: content_subtopic_translations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.content_subtopic_translations_id_seq', 97, true);


--
-- Name: content_subtopics_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.content_subtopics_id_seq', 97, true);


--
-- Name: content_topic_translations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.content_topic_translations_id_seq', 223, true);


--
-- Name: content_topics_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.content_topics_id_seq', 223, true);


--
-- Name: countries_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.countries_id_seq', 8, true);


--
-- Name: country_translations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.country_translations_id_seq', 8, true);


--
-- Name: curricula_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.curricula_id_seq', 8, true);


--
-- Name: curriculum_translations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.curriculum_translations_id_seq', 8, true);


--
-- Name: cycle_translations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cycle_translations_id_seq', 10, true);


--
-- Name: cycles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cycles_id_seq', 10, true);


--
-- Name: directus_activity_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.directus_activity_id_seq', 1, false);


--
-- Name: directus_fields_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.directus_fields_id_seq', 1, false);


--
-- Name: directus_notifications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.directus_notifications_id_seq', 1, false);


--
-- Name: directus_permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.directus_permissions_id_seq', 1, false);


--
-- Name: directus_presets_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.directus_presets_id_seq', 1, false);


--
-- Name: directus_relations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.directus_relations_id_seq', 1, false);


--
-- Name: directus_revisions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.directus_revisions_id_seq', 1, false);


--
-- Name: directus_settings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.directus_settings_id_seq', 1, false);


--
-- Name: directus_webhooks_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.directus_webhooks_id_seq', 1, false);


--
-- Name: downloads_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.downloads_id_seq', 1, false);


--
-- Name: educational_level_translations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.educational_level_translations_id_seq', 2, true);


--
-- Name: educational_levels_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.educational_levels_id_seq', 2, true);


--
-- Name: evaluation_criteria_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.evaluation_criteria_id_seq', 73, true);


--
-- Name: evaluation_criterion_translations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.evaluation_criterion_translations_id_seq', 73, true);


--
-- Name: exercise_results_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.exercise_results_id_seq', 1, false);


--
-- Name: exercise_sessions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.exercise_sessions_id_seq', 1, false);


--
-- Name: grade_translations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.grade_translations_id_seq', 46, true);


--
-- Name: grades_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.grades_id_seq', 46, true);


--
-- Name: grading_results_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.grading_results_id_seq', 1, false);


--
-- Name: grading_submissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.grading_submissions_id_seq', 1, false);


--
-- Name: languages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.languages_id_seq', 4, true);


--
-- Name: plan_pricing_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.plan_pricing_id_seq', 12, true);


--
-- Name: qr_redirects_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.qr_redirects_id_seq', 1, false);


--
-- Name: region_translations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.region_translations_id_seq', 1, false);


--
-- Name: regions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.regions_id_seq', 1, false);


--
-- Name: resource_embeddings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.resource_embeddings_id_seq', 1, false);


--
-- Name: resource_type_translations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.resource_type_translations_id_seq', 4, true);


--
-- Name: resource_types_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.resource_types_id_seq', 4, true);


--
-- Name: resources_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.resources_id_seq', 1, false);


--
-- Name: search_keywords_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.search_keywords_id_seq', 1, false);


--
-- Name: seo_urls_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.seo_urls_id_seq', 1, false);


--
-- Name: subject_translations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.subject_translations_id_seq', 2, true);


--
-- Name: subjects_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.subjects_id_seq', 1, true);


--
-- Name: subscription_plans_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.subscription_plans_id_seq', 3, true);


--
-- Name: user_favorites_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.user_favorites_id_seq', 1, false);


--
-- Name: user_subscriptions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.user_subscriptions_id_seq', 1, false);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 1, false);


--
-- Name: behavior_events behavior_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.behavior_events
    ADD CONSTRAINT behavior_events_pkey PRIMARY KEY (id);


--
-- Name: competencies competencies_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competencies
    ADD CONSTRAINT competencies_pkey PRIMARY KEY (id);


--
-- Name: competency_translations competency_translations_competency_id_language_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competency_translations
    ADD CONSTRAINT competency_translations_competency_id_language_id_key UNIQUE (competency_id, language_id);


--
-- Name: competency_translations competency_translations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competency_translations
    ADD CONSTRAINT competency_translations_pkey PRIMARY KEY (id);


--
-- Name: content_relations content_relations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_relations
    ADD CONSTRAINT content_relations_pkey PRIMARY KEY (id);


--
-- Name: content_relations content_relations_source_type_source_id_target_type_target__key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_relations
    ADD CONSTRAINT content_relations_source_type_source_id_target_type_target__key UNIQUE (source_type, source_id, target_type, target_id, relation_type);


--
-- Name: content_sense_translations content_sense_translations_content_sense_id_language_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_sense_translations
    ADD CONSTRAINT content_sense_translations_content_sense_id_language_id_key UNIQUE (content_sense_id, language_id);


--
-- Name: content_sense_translations content_sense_translations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_sense_translations
    ADD CONSTRAINT content_sense_translations_pkey PRIMARY KEY (id);


--
-- Name: content_senses content_senses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_senses
    ADD CONSTRAINT content_senses_pkey PRIMARY KEY (id);


--
-- Name: content_senses content_senses_subject_curriculum_sort_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_senses
    ADD CONSTRAINT content_senses_subject_curriculum_sort_key UNIQUE (subject_id, curriculum_id, sort_order);


--
-- Name: content_subtopic_translations content_subtopic_translations_content_subtopic_id_language__key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_subtopic_translations
    ADD CONSTRAINT content_subtopic_translations_content_subtopic_id_language__key UNIQUE (content_subtopic_id, language_id);


--
-- Name: content_subtopic_translations content_subtopic_translations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_subtopic_translations
    ADD CONSTRAINT content_subtopic_translations_pkey PRIMARY KEY (id);


--
-- Name: content_subtopics content_subtopics_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_subtopics
    ADD CONSTRAINT content_subtopics_pkey PRIMARY KEY (id);


--
-- Name: content_topic_translations content_topic_translations_content_topic_id_language_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_topic_translations
    ADD CONSTRAINT content_topic_translations_content_topic_id_language_id_key UNIQUE (content_topic_id, language_id);


--
-- Name: content_topic_translations content_topic_translations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_topic_translations
    ADD CONSTRAINT content_topic_translations_pkey PRIMARY KEY (id);


--
-- Name: content_topics content_topics_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_topics
    ADD CONSTRAINT content_topics_pkey PRIMARY KEY (id);


--
-- Name: countries countries_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.countries
    ADD CONSTRAINT countries_code_key UNIQUE (code);


--
-- Name: countries countries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.countries
    ADD CONSTRAINT countries_pkey PRIMARY KEY (id);


--
-- Name: country_translations country_translations_country_id_language_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.country_translations
    ADD CONSTRAINT country_translations_country_id_language_id_key UNIQUE (country_id, language_id);


--
-- Name: country_translations country_translations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.country_translations
    ADD CONSTRAINT country_translations_pkey PRIMARY KEY (id);


--
-- Name: curricula curricula_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.curricula
    ADD CONSTRAINT curricula_pkey PRIMARY KEY (id);


--
-- Name: curriculum_translations curriculum_translations_curriculum_id_language_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.curriculum_translations
    ADD CONSTRAINT curriculum_translations_curriculum_id_language_id_key UNIQUE (curriculum_id, language_id);


--
-- Name: curriculum_translations curriculum_translations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.curriculum_translations
    ADD CONSTRAINT curriculum_translations_pkey PRIMARY KEY (id);


--
-- Name: cycle_translations cycle_translations_cycle_id_language_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cycle_translations
    ADD CONSTRAINT cycle_translations_cycle_id_language_id_key UNIQUE (cycle_id, language_id);


--
-- Name: cycle_translations cycle_translations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cycle_translations
    ADD CONSTRAINT cycle_translations_pkey PRIMARY KEY (id);


--
-- Name: cycles cycles_curriculum_level_sort_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cycles
    ADD CONSTRAINT cycles_curriculum_level_sort_key UNIQUE (curriculum_id, educational_level_id, sort_order);


--
-- Name: cycles cycles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cycles
    ADD CONSTRAINT cycles_pkey PRIMARY KEY (id);


--
-- Name: directus_access directus_access_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_access
    ADD CONSTRAINT directus_access_pkey PRIMARY KEY (id);


--
-- Name: directus_activity directus_activity_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_activity
    ADD CONSTRAINT directus_activity_pkey PRIMARY KEY (id);


--
-- Name: directus_collections directus_collections_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_collections
    ADD CONSTRAINT directus_collections_pkey PRIMARY KEY (collection);


--
-- Name: directus_comments directus_comments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_comments
    ADD CONSTRAINT directus_comments_pkey PRIMARY KEY (id);


--
-- Name: directus_dashboards directus_dashboards_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_dashboards
    ADD CONSTRAINT directus_dashboards_pkey PRIMARY KEY (id);


--
-- Name: directus_extensions directus_extensions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_extensions
    ADD CONSTRAINT directus_extensions_pkey PRIMARY KEY (id);


--
-- Name: directus_fields directus_fields_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_fields
    ADD CONSTRAINT directus_fields_pkey PRIMARY KEY (id);


--
-- Name: directus_files directus_files_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_files
    ADD CONSTRAINT directus_files_pkey PRIMARY KEY (id);


--
-- Name: directus_flows directus_flows_operation_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_flows
    ADD CONSTRAINT directus_flows_operation_unique UNIQUE (operation);


--
-- Name: directus_flows directus_flows_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_flows
    ADD CONSTRAINT directus_flows_pkey PRIMARY KEY (id);


--
-- Name: directus_folders directus_folders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_folders
    ADD CONSTRAINT directus_folders_pkey PRIMARY KEY (id);


--
-- Name: directus_migrations directus_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_migrations
    ADD CONSTRAINT directus_migrations_pkey PRIMARY KEY (version);


--
-- Name: directus_notifications directus_notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_notifications
    ADD CONSTRAINT directus_notifications_pkey PRIMARY KEY (id);


--
-- Name: directus_operations directus_operations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_operations
    ADD CONSTRAINT directus_operations_pkey PRIMARY KEY (id);


--
-- Name: directus_operations directus_operations_reject_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_operations
    ADD CONSTRAINT directus_operations_reject_unique UNIQUE (reject);


--
-- Name: directus_operations directus_operations_resolve_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_operations
    ADD CONSTRAINT directus_operations_resolve_unique UNIQUE (resolve);


--
-- Name: directus_panels directus_panels_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_panels
    ADD CONSTRAINT directus_panels_pkey PRIMARY KEY (id);


--
-- Name: directus_permissions directus_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_permissions
    ADD CONSTRAINT directus_permissions_pkey PRIMARY KEY (id);


--
-- Name: directus_policies directus_policies_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_policies
    ADD CONSTRAINT directus_policies_pkey PRIMARY KEY (id);


--
-- Name: directus_presets directus_presets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_presets
    ADD CONSTRAINT directus_presets_pkey PRIMARY KEY (id);


--
-- Name: directus_relations directus_relations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_relations
    ADD CONSTRAINT directus_relations_pkey PRIMARY KEY (id);


--
-- Name: directus_revisions directus_revisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_revisions
    ADD CONSTRAINT directus_revisions_pkey PRIMARY KEY (id);


--
-- Name: directus_roles directus_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_roles
    ADD CONSTRAINT directus_roles_pkey PRIMARY KEY (id);


--
-- Name: directus_sessions directus_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_sessions
    ADD CONSTRAINT directus_sessions_pkey PRIMARY KEY (token);


--
-- Name: directus_settings directus_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_settings
    ADD CONSTRAINT directus_settings_pkey PRIMARY KEY (id);


--
-- Name: directus_shares directus_shares_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_shares
    ADD CONSTRAINT directus_shares_pkey PRIMARY KEY (id);


--
-- Name: directus_translations directus_translations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_translations
    ADD CONSTRAINT directus_translations_pkey PRIMARY KEY (id);


--
-- Name: directus_users directus_users_email_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_users
    ADD CONSTRAINT directus_users_email_unique UNIQUE (email);


--
-- Name: directus_users directus_users_external_identifier_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_users
    ADD CONSTRAINT directus_users_external_identifier_unique UNIQUE (external_identifier);


--
-- Name: directus_users directus_users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_users
    ADD CONSTRAINT directus_users_pkey PRIMARY KEY (id);


--
-- Name: directus_users directus_users_token_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_users
    ADD CONSTRAINT directus_users_token_unique UNIQUE (token);


--
-- Name: directus_versions directus_versions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_versions
    ADD CONSTRAINT directus_versions_pkey PRIMARY KEY (id);


--
-- Name: directus_webhooks directus_webhooks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_webhooks
    ADD CONSTRAINT directus_webhooks_pkey PRIMARY KEY (id);


--
-- Name: downloads downloads_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.downloads
    ADD CONSTRAINT downloads_pkey PRIMARY KEY (id);


--
-- Name: educational_level_translations educational_level_translation_educational_level_id_language_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.educational_level_translations
    ADD CONSTRAINT educational_level_translation_educational_level_id_language_key UNIQUE (educational_level_id, language_id);


--
-- Name: educational_level_translations educational_level_translations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.educational_level_translations
    ADD CONSTRAINT educational_level_translations_pkey PRIMARY KEY (id);


--
-- Name: educational_levels educational_levels_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.educational_levels
    ADD CONSTRAINT educational_levels_pkey PRIMARY KEY (id);


--
-- Name: evaluation_criteria evaluation_criteria_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_criteria
    ADD CONSTRAINT evaluation_criteria_pkey PRIMARY KEY (id);


--
-- Name: evaluation_criterion_translations evaluation_criterion_translat_evaluation_criterion_id_langu_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_criterion_translations
    ADD CONSTRAINT evaluation_criterion_translat_evaluation_criterion_id_langu_key UNIQUE (evaluation_criterion_id, language_id);


--
-- Name: evaluation_criterion_translations evaluation_criterion_translations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_criterion_translations
    ADD CONSTRAINT evaluation_criterion_translations_pkey PRIMARY KEY (id);


--
-- Name: exercise_results exercise_results_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exercise_results
    ADD CONSTRAINT exercise_results_pkey PRIMARY KEY (id);


--
-- Name: exercise_sessions exercise_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exercise_sessions
    ADD CONSTRAINT exercise_sessions_pkey PRIMARY KEY (id);


--
-- Name: grade_translations grade_translations_grade_id_language_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grade_translations
    ADD CONSTRAINT grade_translations_grade_id_language_id_key UNIQUE (grade_id, language_id);


--
-- Name: grade_translations grade_translations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grade_translations
    ADD CONSTRAINT grade_translations_pkey PRIMARY KEY (id);


--
-- Name: grades grades_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grades
    ADD CONSTRAINT grades_pkey PRIMARY KEY (id);


--
-- Name: grading_results grading_results_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grading_results
    ADD CONSTRAINT grading_results_pkey PRIMARY KEY (id);


--
-- Name: grading_submissions grading_submissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grading_submissions
    ADD CONSTRAINT grading_submissions_pkey PRIMARY KEY (id);


--
-- Name: languages languages_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.languages
    ADD CONSTRAINT languages_code_key UNIQUE (code);


--
-- Name: languages languages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.languages
    ADD CONSTRAINT languages_pkey PRIMARY KEY (id);


--
-- Name: plan_pricing plan_pricing_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plan_pricing
    ADD CONSTRAINT plan_pricing_pkey PRIMARY KEY (id);


--
-- Name: plan_pricing plan_pricing_plan_id_country_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plan_pricing
    ADD CONSTRAINT plan_pricing_plan_id_country_id_key UNIQUE (plan_id, country_id);


--
-- Name: qr_redirects qr_redirects_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.qr_redirects
    ADD CONSTRAINT qr_redirects_pkey PRIMARY KEY (id);


--
-- Name: qr_redirects qr_redirects_short_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.qr_redirects
    ADD CONSTRAINT qr_redirects_short_code_key UNIQUE (short_code);


--
-- Name: region_translations region_translations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.region_translations
    ADD CONSTRAINT region_translations_pkey PRIMARY KEY (id);


--
-- Name: region_translations region_translations_region_id_language_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.region_translations
    ADD CONSTRAINT region_translations_region_id_language_id_key UNIQUE (region_id, language_id);


--
-- Name: regions regions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.regions
    ADD CONSTRAINT regions_pkey PRIMARY KEY (id);


--
-- Name: resource_embeddings resource_embeddings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resource_embeddings
    ADD CONSTRAINT resource_embeddings_pkey PRIMARY KEY (id);


--
-- Name: resource_embeddings resource_embeddings_resource_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resource_embeddings
    ADD CONSTRAINT resource_embeddings_resource_id_key UNIQUE (resource_id);


--
-- Name: resource_taxonomies resource_taxonomies_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resource_taxonomies
    ADD CONSTRAINT resource_taxonomies_pkey PRIMARY KEY (resource_id, taxonomy_type, taxonomy_id);


--
-- Name: resource_type_translations resource_type_translations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resource_type_translations
    ADD CONSTRAINT resource_type_translations_pkey PRIMARY KEY (id);


--
-- Name: resource_type_translations resource_type_translations_resource_type_id_language_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resource_type_translations
    ADD CONSTRAINT resource_type_translations_resource_type_id_language_id_key UNIQUE (resource_type_id, language_id);


--
-- Name: resource_types resource_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resource_types
    ADD CONSTRAINT resource_types_pkey PRIMARY KEY (id);


--
-- Name: resources resources_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resources
    ADD CONSTRAINT resources_pkey PRIMARY KEY (id);


--
-- Name: search_keywords search_keywords_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.search_keywords
    ADD CONSTRAINT search_keywords_pkey PRIMARY KEY (id);


--
-- Name: seo_urls seo_urls_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.seo_urls
    ADD CONSTRAINT seo_urls_pkey PRIMARY KEY (id);


--
-- Name: seo_urls seo_urls_url_path_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.seo_urls
    ADD CONSTRAINT seo_urls_url_path_key UNIQUE (url_path);


--
-- Name: subject_translations subject_translations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subject_translations
    ADD CONSTRAINT subject_translations_pkey PRIMARY KEY (id);


--
-- Name: subject_translations subject_translations_subject_id_language_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subject_translations
    ADD CONSTRAINT subject_translations_subject_id_language_id_key UNIQUE (subject_id, language_id);


--
-- Name: subjects subjects_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subjects
    ADD CONSTRAINT subjects_pkey PRIMARY KEY (id);


--
-- Name: subscription_plans subscription_plans_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_plans
    ADD CONSTRAINT subscription_plans_pkey PRIMARY KEY (id);


--
-- Name: user_favorites user_favorites_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_favorites
    ADD CONSTRAINT user_favorites_pkey PRIMARY KEY (id);


--
-- Name: user_favorites user_favorites_user_id_resource_id_collection_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_favorites
    ADD CONSTRAINT user_favorites_user_id_resource_id_collection_name_key UNIQUE (user_id, resource_id, collection_name);


--
-- Name: user_subscriptions user_subscriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_subscriptions
    ADD CONSTRAINT user_subscriptions_pkey PRIMARY KEY (id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: idx_behavior_events_country; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_behavior_events_country ON public.behavior_events USING btree (country_code);


--
-- Name: idx_behavior_events_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_behavior_events_created ON public.behavior_events USING btree (created_at);


--
-- Name: idx_behavior_events_entity; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_behavior_events_entity ON public.behavior_events USING btree (entity_type, entity_id);


--
-- Name: idx_behavior_events_no_result; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_behavior_events_no_result ON public.behavior_events USING btree (created_at) WHERE ((event_type)::text = 'search_no_result'::text);


--
-- Name: idx_behavior_events_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_behavior_events_type ON public.behavior_events USING btree (event_type);


--
-- Name: idx_behavior_events_type_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_behavior_events_type_created ON public.behavior_events USING btree (event_type, created_at);


--
-- Name: idx_behavior_events_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_behavior_events_user ON public.behavior_events USING btree (user_id);


--
-- Name: idx_content_relations_source; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_content_relations_source ON public.content_relations USING btree (source_type, source_id);


--
-- Name: idx_content_relations_target; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_content_relations_target ON public.content_relations USING btree (target_type, target_id);


--
-- Name: idx_content_relations_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_content_relations_type ON public.content_relations USING btree (relation_type);


--
-- Name: idx_content_senses_curriculum; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_content_senses_curriculum ON public.content_senses USING btree (curriculum_id);


--
-- Name: idx_cycles_curriculum; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_cycles_curriculum ON public.cycles USING btree (curriculum_id);


--
-- Name: idx_downloads_resource; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_downloads_resource ON public.downloads USING btree (resource_id);


--
-- Name: idx_downloads_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_downloads_user ON public.downloads USING btree (user_id);


--
-- Name: idx_exercise_results_correct; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_exercise_results_correct ON public.exercise_results USING btree (session_id, is_correct);


--
-- Name: idx_exercise_results_session; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_exercise_results_session ON public.exercise_results USING btree (session_id);


--
-- Name: idx_exercise_sessions_grade; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_exercise_sessions_grade ON public.exercise_sessions USING btree (grade_id);


--
-- Name: idx_exercise_sessions_started; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_exercise_sessions_started ON public.exercise_sessions USING btree (started_at);


--
-- Name: idx_exercise_sessions_subtopic; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_exercise_sessions_subtopic ON public.exercise_sessions USING btree (content_subtopic_id);


--
-- Name: idx_exercise_sessions_topic; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_exercise_sessions_topic ON public.exercise_sessions USING btree (content_topic_id);


--
-- Name: idx_exercise_sessions_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_exercise_sessions_user ON public.exercise_sessions USING btree (user_id);


--
-- Name: idx_grading_results_correct; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_grading_results_correct ON public.grading_results USING btree (submission_id, is_correct);


--
-- Name: idx_grading_results_error_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_grading_results_error_type ON public.grading_results USING btree (error_type);


--
-- Name: idx_grading_results_submission; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_grading_results_submission ON public.grading_results USING btree (submission_id);


--
-- Name: idx_grading_submissions_resource; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_grading_submissions_resource ON public.grading_submissions USING btree (resource_id);


--
-- Name: idx_grading_submissions_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_grading_submissions_status ON public.grading_submissions USING btree (status);


--
-- Name: idx_grading_submissions_submitted; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_grading_submissions_submitted ON public.grading_submissions USING btree (submitted_at);


--
-- Name: idx_grading_submissions_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_grading_submissions_user ON public.grading_submissions USING btree (user_id);


--
-- Name: idx_plan_pricing_country; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_plan_pricing_country ON public.plan_pricing USING btree (country_id);


--
-- Name: idx_plan_pricing_plan; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_plan_pricing_plan ON public.plan_pricing USING btree (plan_id);


--
-- Name: idx_qr_redirects_code; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_qr_redirects_code ON public.qr_redirects USING btree (short_code);


--
-- Name: idx_qr_redirects_resource; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_qr_redirects_resource ON public.qr_redirects USING btree (resource_id);


--
-- Name: idx_resource_embeddings_vector; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_resource_embeddings_vector ON public.resource_embeddings USING hnsw (embedding public.vector_cosine_ops);


--
-- Name: idx_resource_taxonomies_taxonomy; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_resource_taxonomies_taxonomy ON public.resource_taxonomies USING btree (taxonomy_type, taxonomy_id);


--
-- Name: idx_search_keywords_keyword; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_search_keywords_keyword ON public.search_keywords USING btree (keyword);


--
-- Name: idx_seo_urls_intent; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_seo_urls_intent ON public.seo_urls USING btree (keyword_intent);


--
-- Name: idx_seo_urls_volume; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_seo_urls_volume ON public.seo_urls USING btree (search_volume DESC NULLS LAST);


--
-- Name: idx_user_favorites_collection; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_favorites_collection ON public.user_favorites USING btree (user_id, collection_name);


--
-- Name: idx_user_favorites_resource; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_favorites_resource ON public.user_favorites USING btree (resource_id);


--
-- Name: idx_user_favorites_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_favorites_user ON public.user_favorites USING btree (user_id);


--
-- Name: behavior_events trg_log_qr_scan; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_log_qr_scan AFTER INSERT ON public.behavior_events FOR EACH ROW WHEN (((new.event_type)::text = 'qr_scan'::text)) EXECUTE FUNCTION public.fn_log_qr_scan();


--
-- Name: behavior_events behavior_events_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.behavior_events
    ADD CONSTRAINT behavior_events_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: competencies competencies_curriculum_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competencies
    ADD CONSTRAINT competencies_curriculum_id_fkey FOREIGN KEY (curriculum_id) REFERENCES public.curricula(id);


--
-- Name: competency_translations competency_translations_competency_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competency_translations
    ADD CONSTRAINT competency_translations_competency_id_fkey FOREIGN KEY (competency_id) REFERENCES public.competencies(id) ON DELETE CASCADE;


--
-- Name: competency_translations competency_translations_language_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competency_translations
    ADD CONSTRAINT competency_translations_language_id_fkey FOREIGN KEY (language_id) REFERENCES public.languages(id);


--
-- Name: content_sense_translations content_sense_translations_content_sense_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_sense_translations
    ADD CONSTRAINT content_sense_translations_content_sense_id_fkey FOREIGN KEY (content_sense_id) REFERENCES public.content_senses(id) ON DELETE CASCADE;


--
-- Name: content_sense_translations content_sense_translations_language_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_sense_translations
    ADD CONSTRAINT content_sense_translations_language_id_fkey FOREIGN KEY (language_id) REFERENCES public.languages(id);


--
-- Name: content_senses content_senses_curriculum_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_senses
    ADD CONSTRAINT content_senses_curriculum_id_fkey FOREIGN KEY (curriculum_id) REFERENCES public.curricula(id);


--
-- Name: content_senses content_senses_subject_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_senses
    ADD CONSTRAINT content_senses_subject_id_fkey FOREIGN KEY (subject_id) REFERENCES public.subjects(id);


--
-- Name: content_subtopic_translations content_subtopic_translations_content_subtopic_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_subtopic_translations
    ADD CONSTRAINT content_subtopic_translations_content_subtopic_id_fkey FOREIGN KEY (content_subtopic_id) REFERENCES public.content_subtopics(id) ON DELETE CASCADE;


--
-- Name: content_subtopic_translations content_subtopic_translations_language_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_subtopic_translations
    ADD CONSTRAINT content_subtopic_translations_language_id_fkey FOREIGN KEY (language_id) REFERENCES public.languages(id);


--
-- Name: content_subtopics content_subtopics_content_topic_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_subtopics
    ADD CONSTRAINT content_subtopics_content_topic_id_fkey FOREIGN KEY (content_topic_id) REFERENCES public.content_topics(id);


--
-- Name: content_topic_translations content_topic_translations_content_topic_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_topic_translations
    ADD CONSTRAINT content_topic_translations_content_topic_id_fkey FOREIGN KEY (content_topic_id) REFERENCES public.content_topics(id) ON DELETE CASCADE;


--
-- Name: content_topic_translations content_topic_translations_language_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_topic_translations
    ADD CONSTRAINT content_topic_translations_language_id_fkey FOREIGN KEY (language_id) REFERENCES public.languages(id);


--
-- Name: content_topics content_topics_content_sense_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.content_topics
    ADD CONSTRAINT content_topics_content_sense_id_fkey FOREIGN KEY (content_sense_id) REFERENCES public.content_senses(id);


--
-- Name: country_translations country_translations_country_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.country_translations
    ADD CONSTRAINT country_translations_country_id_fkey FOREIGN KEY (country_id) REFERENCES public.countries(id) ON DELETE CASCADE;


--
-- Name: country_translations country_translations_language_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.country_translations
    ADD CONSTRAINT country_translations_language_id_fkey FOREIGN KEY (language_id) REFERENCES public.languages(id);


--
-- Name: curricula curricula_country_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.curricula
    ADD CONSTRAINT curricula_country_id_fkey FOREIGN KEY (country_id) REFERENCES public.countries(id);


--
-- Name: curricula curricula_region_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.curricula
    ADD CONSTRAINT curricula_region_id_fkey FOREIGN KEY (region_id) REFERENCES public.regions(id);


--
-- Name: curriculum_translations curriculum_translations_curriculum_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.curriculum_translations
    ADD CONSTRAINT curriculum_translations_curriculum_id_fkey FOREIGN KEY (curriculum_id) REFERENCES public.curricula(id) ON DELETE CASCADE;


--
-- Name: curriculum_translations curriculum_translations_language_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.curriculum_translations
    ADD CONSTRAINT curriculum_translations_language_id_fkey FOREIGN KEY (language_id) REFERENCES public.languages(id);


--
-- Name: cycle_translations cycle_translations_cycle_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cycle_translations
    ADD CONSTRAINT cycle_translations_cycle_id_fkey FOREIGN KEY (cycle_id) REFERENCES public.cycles(id) ON DELETE CASCADE;


--
-- Name: cycle_translations cycle_translations_language_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cycle_translations
    ADD CONSTRAINT cycle_translations_language_id_fkey FOREIGN KEY (language_id) REFERENCES public.languages(id);


--
-- Name: cycles cycles_curriculum_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cycles
    ADD CONSTRAINT cycles_curriculum_id_fkey FOREIGN KEY (curriculum_id) REFERENCES public.curricula(id);


--
-- Name: cycles cycles_educational_level_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cycles
    ADD CONSTRAINT cycles_educational_level_id_fkey FOREIGN KEY (educational_level_id) REFERENCES public.educational_levels(id);


--
-- Name: directus_access directus_access_policy_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_access
    ADD CONSTRAINT directus_access_policy_foreign FOREIGN KEY (policy) REFERENCES public.directus_policies(id) ON DELETE CASCADE;


--
-- Name: directus_access directus_access_role_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_access
    ADD CONSTRAINT directus_access_role_foreign FOREIGN KEY (role) REFERENCES public.directus_roles(id) ON DELETE CASCADE;


--
-- Name: directus_access directus_access_user_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_access
    ADD CONSTRAINT directus_access_user_foreign FOREIGN KEY ("user") REFERENCES public.directus_users(id) ON DELETE CASCADE;


--
-- Name: directus_collections directus_collections_group_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_collections
    ADD CONSTRAINT directus_collections_group_foreign FOREIGN KEY ("group") REFERENCES public.directus_collections(collection);


--
-- Name: directus_comments directus_comments_user_created_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_comments
    ADD CONSTRAINT directus_comments_user_created_foreign FOREIGN KEY (user_created) REFERENCES public.directus_users(id) ON DELETE SET NULL;


--
-- Name: directus_comments directus_comments_user_updated_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_comments
    ADD CONSTRAINT directus_comments_user_updated_foreign FOREIGN KEY (user_updated) REFERENCES public.directus_users(id);


--
-- Name: directus_dashboards directus_dashboards_user_created_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_dashboards
    ADD CONSTRAINT directus_dashboards_user_created_foreign FOREIGN KEY (user_created) REFERENCES public.directus_users(id) ON DELETE SET NULL;


--
-- Name: directus_files directus_files_folder_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_files
    ADD CONSTRAINT directus_files_folder_foreign FOREIGN KEY (folder) REFERENCES public.directus_folders(id) ON DELETE SET NULL;


--
-- Name: directus_files directus_files_modified_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_files
    ADD CONSTRAINT directus_files_modified_by_foreign FOREIGN KEY (modified_by) REFERENCES public.directus_users(id);


--
-- Name: directus_files directus_files_uploaded_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_files
    ADD CONSTRAINT directus_files_uploaded_by_foreign FOREIGN KEY (uploaded_by) REFERENCES public.directus_users(id);


--
-- Name: directus_flows directus_flows_user_created_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_flows
    ADD CONSTRAINT directus_flows_user_created_foreign FOREIGN KEY (user_created) REFERENCES public.directus_users(id) ON DELETE SET NULL;


--
-- Name: directus_folders directus_folders_parent_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_folders
    ADD CONSTRAINT directus_folders_parent_foreign FOREIGN KEY (parent) REFERENCES public.directus_folders(id);


--
-- Name: directus_notifications directus_notifications_recipient_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_notifications
    ADD CONSTRAINT directus_notifications_recipient_foreign FOREIGN KEY (recipient) REFERENCES public.directus_users(id) ON DELETE CASCADE;


--
-- Name: directus_notifications directus_notifications_sender_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_notifications
    ADD CONSTRAINT directus_notifications_sender_foreign FOREIGN KEY (sender) REFERENCES public.directus_users(id);


--
-- Name: directus_operations directus_operations_flow_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_operations
    ADD CONSTRAINT directus_operations_flow_foreign FOREIGN KEY (flow) REFERENCES public.directus_flows(id) ON DELETE CASCADE;


--
-- Name: directus_operations directus_operations_reject_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_operations
    ADD CONSTRAINT directus_operations_reject_foreign FOREIGN KEY (reject) REFERENCES public.directus_operations(id);


--
-- Name: directus_operations directus_operations_resolve_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_operations
    ADD CONSTRAINT directus_operations_resolve_foreign FOREIGN KEY (resolve) REFERENCES public.directus_operations(id);


--
-- Name: directus_operations directus_operations_user_created_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_operations
    ADD CONSTRAINT directus_operations_user_created_foreign FOREIGN KEY (user_created) REFERENCES public.directus_users(id) ON DELETE SET NULL;


--
-- Name: directus_panels directus_panels_dashboard_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_panels
    ADD CONSTRAINT directus_panels_dashboard_foreign FOREIGN KEY (dashboard) REFERENCES public.directus_dashboards(id) ON DELETE CASCADE;


--
-- Name: directus_panels directus_panels_user_created_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_panels
    ADD CONSTRAINT directus_panels_user_created_foreign FOREIGN KEY (user_created) REFERENCES public.directus_users(id) ON DELETE SET NULL;


--
-- Name: directus_permissions directus_permissions_policy_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_permissions
    ADD CONSTRAINT directus_permissions_policy_foreign FOREIGN KEY (policy) REFERENCES public.directus_policies(id) ON DELETE CASCADE;


--
-- Name: directus_presets directus_presets_role_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_presets
    ADD CONSTRAINT directus_presets_role_foreign FOREIGN KEY (role) REFERENCES public.directus_roles(id) ON DELETE CASCADE;


--
-- Name: directus_presets directus_presets_user_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_presets
    ADD CONSTRAINT directus_presets_user_foreign FOREIGN KEY ("user") REFERENCES public.directus_users(id) ON DELETE CASCADE;


--
-- Name: directus_revisions directus_revisions_activity_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_revisions
    ADD CONSTRAINT directus_revisions_activity_foreign FOREIGN KEY (activity) REFERENCES public.directus_activity(id) ON DELETE CASCADE;


--
-- Name: directus_revisions directus_revisions_parent_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_revisions
    ADD CONSTRAINT directus_revisions_parent_foreign FOREIGN KEY (parent) REFERENCES public.directus_revisions(id);


--
-- Name: directus_revisions directus_revisions_version_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_revisions
    ADD CONSTRAINT directus_revisions_version_foreign FOREIGN KEY (version) REFERENCES public.directus_versions(id) ON DELETE CASCADE;


--
-- Name: directus_roles directus_roles_parent_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_roles
    ADD CONSTRAINT directus_roles_parent_foreign FOREIGN KEY (parent) REFERENCES public.directus_roles(id);


--
-- Name: directus_sessions directus_sessions_share_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_sessions
    ADD CONSTRAINT directus_sessions_share_foreign FOREIGN KEY (share) REFERENCES public.directus_shares(id) ON DELETE CASCADE;


--
-- Name: directus_sessions directus_sessions_user_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_sessions
    ADD CONSTRAINT directus_sessions_user_foreign FOREIGN KEY ("user") REFERENCES public.directus_users(id) ON DELETE CASCADE;


--
-- Name: directus_settings directus_settings_project_logo_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_settings
    ADD CONSTRAINT directus_settings_project_logo_foreign FOREIGN KEY (project_logo) REFERENCES public.directus_files(id);


--
-- Name: directus_settings directus_settings_public_background_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_settings
    ADD CONSTRAINT directus_settings_public_background_foreign FOREIGN KEY (public_background) REFERENCES public.directus_files(id);


--
-- Name: directus_settings directus_settings_public_favicon_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_settings
    ADD CONSTRAINT directus_settings_public_favicon_foreign FOREIGN KEY (public_favicon) REFERENCES public.directus_files(id);


--
-- Name: directus_settings directus_settings_public_foreground_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_settings
    ADD CONSTRAINT directus_settings_public_foreground_foreign FOREIGN KEY (public_foreground) REFERENCES public.directus_files(id);


--
-- Name: directus_settings directus_settings_public_registration_role_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_settings
    ADD CONSTRAINT directus_settings_public_registration_role_foreign FOREIGN KEY (public_registration_role) REFERENCES public.directus_roles(id) ON DELETE SET NULL;


--
-- Name: directus_settings directus_settings_storage_default_folder_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_settings
    ADD CONSTRAINT directus_settings_storage_default_folder_foreign FOREIGN KEY (storage_default_folder) REFERENCES public.directus_folders(id) ON DELETE SET NULL;


--
-- Name: directus_shares directus_shares_collection_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_shares
    ADD CONSTRAINT directus_shares_collection_foreign FOREIGN KEY (collection) REFERENCES public.directus_collections(collection) ON DELETE CASCADE;


--
-- Name: directus_shares directus_shares_role_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_shares
    ADD CONSTRAINT directus_shares_role_foreign FOREIGN KEY (role) REFERENCES public.directus_roles(id) ON DELETE CASCADE;


--
-- Name: directus_shares directus_shares_user_created_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_shares
    ADD CONSTRAINT directus_shares_user_created_foreign FOREIGN KEY (user_created) REFERENCES public.directus_users(id) ON DELETE SET NULL;


--
-- Name: directus_users directus_users_role_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_users
    ADD CONSTRAINT directus_users_role_foreign FOREIGN KEY (role) REFERENCES public.directus_roles(id) ON DELETE SET NULL;


--
-- Name: directus_versions directus_versions_collection_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_versions
    ADD CONSTRAINT directus_versions_collection_foreign FOREIGN KEY (collection) REFERENCES public.directus_collections(collection) ON DELETE CASCADE;


--
-- Name: directus_versions directus_versions_user_created_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_versions
    ADD CONSTRAINT directus_versions_user_created_foreign FOREIGN KEY (user_created) REFERENCES public.directus_users(id) ON DELETE SET NULL;


--
-- Name: directus_versions directus_versions_user_updated_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_versions
    ADD CONSTRAINT directus_versions_user_updated_foreign FOREIGN KEY (user_updated) REFERENCES public.directus_users(id);


--
-- Name: directus_webhooks directus_webhooks_migrated_flow_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.directus_webhooks
    ADD CONSTRAINT directus_webhooks_migrated_flow_foreign FOREIGN KEY (migrated_flow) REFERENCES public.directus_flows(id) ON DELETE SET NULL;


--
-- Name: downloads downloads_resource_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.downloads
    ADD CONSTRAINT downloads_resource_id_fkey FOREIGN KEY (resource_id) REFERENCES public.resources(id);


--
-- Name: downloads downloads_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.downloads
    ADD CONSTRAINT downloads_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: educational_level_translations educational_level_translations_educational_level_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.educational_level_translations
    ADD CONSTRAINT educational_level_translations_educational_level_id_fkey FOREIGN KEY (educational_level_id) REFERENCES public.educational_levels(id) ON DELETE CASCADE;


--
-- Name: educational_level_translations educational_level_translations_language_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.educational_level_translations
    ADD CONSTRAINT educational_level_translations_language_id_fkey FOREIGN KEY (language_id) REFERENCES public.languages(id);


--
-- Name: evaluation_criteria evaluation_criteria_competency_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_criteria
    ADD CONSTRAINT evaluation_criteria_competency_id_fkey FOREIGN KEY (competency_id) REFERENCES public.competencies(id);


--
-- Name: evaluation_criteria evaluation_criteria_grade_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_criteria
    ADD CONSTRAINT evaluation_criteria_grade_id_fkey FOREIGN KEY (grade_id) REFERENCES public.grades(id);


--
-- Name: evaluation_criterion_translations evaluation_criterion_translations_evaluation_criterion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_criterion_translations
    ADD CONSTRAINT evaluation_criterion_translations_evaluation_criterion_id_fkey FOREIGN KEY (evaluation_criterion_id) REFERENCES public.evaluation_criteria(id) ON DELETE CASCADE;


--
-- Name: evaluation_criterion_translations evaluation_criterion_translations_language_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_criterion_translations
    ADD CONSTRAINT evaluation_criterion_translations_language_id_fkey FOREIGN KEY (language_id) REFERENCES public.languages(id);


--
-- Name: exercise_results exercise_results_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exercise_results
    ADD CONSTRAINT exercise_results_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.exercise_sessions(id) ON DELETE CASCADE;


--
-- Name: exercise_sessions exercise_sessions_content_subtopic_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exercise_sessions
    ADD CONSTRAINT exercise_sessions_content_subtopic_id_fkey FOREIGN KEY (content_subtopic_id) REFERENCES public.content_subtopics(id);


--
-- Name: exercise_sessions exercise_sessions_content_topic_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exercise_sessions
    ADD CONSTRAINT exercise_sessions_content_topic_id_fkey FOREIGN KEY (content_topic_id) REFERENCES public.content_topics(id);


--
-- Name: exercise_sessions exercise_sessions_grade_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exercise_sessions
    ADD CONSTRAINT exercise_sessions_grade_id_fkey FOREIGN KEY (grade_id) REFERENCES public.grades(id);


--
-- Name: exercise_sessions exercise_sessions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.exercise_sessions
    ADD CONSTRAINT exercise_sessions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: grade_translations grade_translations_grade_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grade_translations
    ADD CONSTRAINT grade_translations_grade_id_fkey FOREIGN KEY (grade_id) REFERENCES public.grades(id) ON DELETE CASCADE;


--
-- Name: grade_translations grade_translations_language_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grade_translations
    ADD CONSTRAINT grade_translations_language_id_fkey FOREIGN KEY (language_id) REFERENCES public.languages(id);


--
-- Name: grades grades_cycle_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grades
    ADD CONSTRAINT grades_cycle_id_fkey FOREIGN KEY (cycle_id) REFERENCES public.cycles(id);


--
-- Name: grading_results grading_results_submission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grading_results
    ADD CONSTRAINT grading_results_submission_id_fkey FOREIGN KEY (submission_id) REFERENCES public.grading_submissions(id) ON DELETE CASCADE;


--
-- Name: grading_submissions grading_submissions_resource_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grading_submissions
    ADD CONSTRAINT grading_submissions_resource_id_fkey FOREIGN KEY (resource_id) REFERENCES public.resources(id) ON DELETE CASCADE;


--
-- Name: grading_submissions grading_submissions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grading_submissions
    ADD CONSTRAINT grading_submissions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: plan_pricing plan_pricing_country_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plan_pricing
    ADD CONSTRAINT plan_pricing_country_id_fkey FOREIGN KEY (country_id) REFERENCES public.countries(id) ON DELETE CASCADE;


--
-- Name: plan_pricing plan_pricing_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plan_pricing
    ADD CONSTRAINT plan_pricing_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES public.subscription_plans(id) ON DELETE CASCADE;


--
-- Name: qr_redirects qr_redirects_resource_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.qr_redirects
    ADD CONSTRAINT qr_redirects_resource_id_fkey FOREIGN KEY (resource_id) REFERENCES public.resources(id) ON DELETE CASCADE;


--
-- Name: region_translations region_translations_language_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.region_translations
    ADD CONSTRAINT region_translations_language_id_fkey FOREIGN KEY (language_id) REFERENCES public.languages(id);


--
-- Name: region_translations region_translations_region_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.region_translations
    ADD CONSTRAINT region_translations_region_id_fkey FOREIGN KEY (region_id) REFERENCES public.regions(id) ON DELETE CASCADE;


--
-- Name: regions regions_country_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.regions
    ADD CONSTRAINT regions_country_id_fkey FOREIGN KEY (country_id) REFERENCES public.countries(id);


--
-- Name: resource_embeddings resource_embeddings_resource_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resource_embeddings
    ADD CONSTRAINT resource_embeddings_resource_id_fkey FOREIGN KEY (resource_id) REFERENCES public.resources(id) ON DELETE CASCADE;


--
-- Name: resource_taxonomies resource_taxonomies_resource_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resource_taxonomies
    ADD CONSTRAINT resource_taxonomies_resource_id_fkey FOREIGN KEY (resource_id) REFERENCES public.resources(id) ON DELETE CASCADE;


--
-- Name: resource_type_translations resource_type_translations_language_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resource_type_translations
    ADD CONSTRAINT resource_type_translations_language_id_fkey FOREIGN KEY (language_id) REFERENCES public.languages(id);


--
-- Name: resource_type_translations resource_type_translations_resource_type_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resource_type_translations
    ADD CONSTRAINT resource_type_translations_resource_type_id_fkey FOREIGN KEY (resource_type_id) REFERENCES public.resource_types(id) ON DELETE CASCADE;


--
-- Name: resources resources_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resources
    ADD CONSTRAINT resources_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: resources resources_resource_type_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resources
    ADD CONSTRAINT resources_resource_type_id_fkey FOREIGN KEY (resource_type_id) REFERENCES public.resource_types(id);


--
-- Name: search_keywords search_keywords_resource_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.search_keywords
    ADD CONSTRAINT search_keywords_resource_id_fkey FOREIGN KEY (resource_id) REFERENCES public.resources(id) ON DELETE CASCADE;


--
-- Name: seo_urls seo_urls_resource_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.seo_urls
    ADD CONSTRAINT seo_urls_resource_id_fkey FOREIGN KEY (resource_id) REFERENCES public.resources(id) ON DELETE CASCADE;


--
-- Name: subject_translations subject_translations_language_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subject_translations
    ADD CONSTRAINT subject_translations_language_id_fkey FOREIGN KEY (language_id) REFERENCES public.languages(id);


--
-- Name: subject_translations subject_translations_subject_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subject_translations
    ADD CONSTRAINT subject_translations_subject_id_fkey FOREIGN KEY (subject_id) REFERENCES public.subjects(id) ON DELETE CASCADE;


--
-- Name: user_favorites user_favorites_resource_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_favorites
    ADD CONSTRAINT user_favorites_resource_id_fkey FOREIGN KEY (resource_id) REFERENCES public.resources(id) ON DELETE CASCADE;


--
-- Name: user_favorites user_favorites_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_favorites
    ADD CONSTRAINT user_favorites_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_subscriptions user_subscriptions_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_subscriptions
    ADD CONSTRAINT user_subscriptions_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES public.subscription_plans(id);


--
-- Name: user_subscriptions user_subscriptions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_subscriptions
    ADD CONSTRAINT user_subscriptions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict egw8CvUYgKP6bkxGLmKI5M7VCCAqdInVNlk4Y5Fls3R779xluWd8VWvPHUJr7ie

