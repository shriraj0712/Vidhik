--
-- PostgreSQL database dump
--

\restrict uhUt0SA9s5zbgk6fCuDxxzZHRrdYLL3AKgK03MjF6fnErzx3ZMWBHs7sxlK29cZ

-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.1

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: analysis_legal_references; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.analysis_legal_references (
    ref_id bigint NOT NULL,
    analysis_id bigint NOT NULL,
    section_id bigint,
    law_id bigint,
    citation_text character varying(500) NOT NULL,
    reference_type character varying(50) DEFAULT 'explicit_statutory_mention'::character varying NOT NULL,
    is_verified_in_db boolean DEFAULT false NOT NULL,
    relevance_explanation text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: analysis_legal_references_ref_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.analysis_legal_references_ref_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: analysis_legal_references_ref_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.analysis_legal_references_ref_id_seq OWNED BY public.analysis_legal_references.ref_id;


--
-- Name: article_clauses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.article_clauses (
    clause_id integer NOT NULL,
    article_id integer,
    clause_number character varying(20),
    clause_text text
);


--
-- Name: article_clauses_clause_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.article_clauses_clause_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: article_clauses_clause_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.article_clauses_clause_id_seq OWNED BY public.article_clauses.clause_id;


--
-- Name: article_entities; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.article_entities (
    article_id integer NOT NULL,
    entity_id integer NOT NULL
);


--
-- Name: article_keywords; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.article_keywords (
    article_id integer NOT NULL,
    keyword_id integer NOT NULL
);


--
-- Name: articles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.articles (
    article_id integer NOT NULL,
    article_number character varying(20) NOT NULL,
    title text,
    article_text text NOT NULL,
    part_id integer,
    chapter_id integer,
    source text
);


--
-- Name: articles_article_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.articles_article_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: articles_article_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.articles_article_id_seq OWNED BY public.articles.article_id;


--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_logs (
    audit_id bigint NOT NULL,
    user_id bigint,
    action character varying(100) NOT NULL,
    entity_type character varying(100),
    entity_id bigint,
    description text,
    ip_address character varying(50),
    user_agent text,
    location character varying(200),
    metadata jsonb DEFAULT '{}'::jsonb,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: audit_logs_audit_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.audit_logs_audit_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: audit_logs_audit_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.audit_logs_audit_id_seq OWNED BY public.audit_logs.audit_id;


--
-- Name: authorities; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.authorities (
    authority_id bigint NOT NULL,
    authority_name character varying(300) NOT NULL,
    authority_type character varying(100),
    designation character varying(200),
    court_name character varying(300),
    jurisdiction character varying(200),
    description text,
    address text,
    city character varying(100),
    state character varying(100),
    contact_email character varying(150),
    contact_phone character varying(20),
    website text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: authorities_authority_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.authorities_authority_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: authorities_authority_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.authorities_authority_id_seq OWNED BY public.authorities.authority_id;


--
-- Name: case_authorities; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.case_authorities (
    case_authority_id bigint NOT NULL,
    case_id bigint NOT NULL,
    authority_id bigint NOT NULL,
    authority_role character varying(150),
    notes text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: case_authorities_case_authority_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.case_authorities_case_authority_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: case_authorities_case_authority_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.case_authorities_case_authority_id_seq OWNED BY public.case_authorities.case_authority_id;


--
-- Name: case_classifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.case_classifications (
    classification_id bigint NOT NULL,
    case_id bigint NOT NULL,
    classification character varying(200) NOT NULL,
    confidence_score numeric(5,2),
    classified_by character varying(50) DEFAULT 'system'::character varying,
    explanation text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_classification_confidence CHECK (((confidence_score IS NULL) OR ((confidence_score >= (0)::numeric) AND (confidence_score <= (100)::numeric))))
);


--
-- Name: case_classifications_classification_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.case_classifications_classification_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: case_classifications_classification_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.case_classifications_classification_id_seq OWNED BY public.case_classifications.classification_id;


--
-- Name: case_contexts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.case_contexts (
    context_id bigint NOT NULL,
    case_id bigint NOT NULL,
    user_id bigint,
    title character varying(255),
    original_description text,
    normalized_description text,
    situation_summary text,
    extracted_facts jsonb,
    identified_issues jsonb,
    uncertain_facts jsonb,
    missing_information jsonb,
    case_category character varying(150),
    legal_domain character varying(150),
    jurisdiction character varying(150),
    urgency character varying(50),
    emotional_indicators jsonb,
    legal_matches jsonb,
    ranked_provisions jsonb,
    recommended_authorities jsonb,
    recommended_lawyers jsonb,
    recommended_actions jsonb,
    required_documents jsonb,
    further_procedure jsonb,
    status character varying(50) DEFAULT 'active'::character varying,
    analysis_version integer DEFAULT 1,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: case_contexts_context_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.case_contexts_context_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: case_contexts_context_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.case_contexts_context_id_seq OWNED BY public.case_contexts.context_id;


--
-- Name: case_documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.case_documents (
    document_id bigint NOT NULL,
    case_id bigint NOT NULL,
    client_id bigint,
    title character varying(300) NOT NULL,
    document_type character varying(100),
    file_path text,
    file_size bigint DEFAULT 0,
    mime_type character varying(100),
    notes text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    document_name character varying(300),
    file_size_bytes bigint,
    description text,
    upload_status character varying(50) DEFAULT 'uploaded'::character varying,
    lawyer_id bigint
);


--
-- Name: case_documents_document_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.case_documents_document_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: case_documents_document_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.case_documents_document_id_seq OWNED BY public.case_documents.document_id;


--
-- Name: case_hearings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.case_hearings (
    hearing_id bigint NOT NULL,
    case_id bigint NOT NULL,
    hearing_date date NOT NULL,
    hearing_time time without time zone,
    court_name character varying(300),
    court_hall character varying(100),
    judge_name character varying(200),
    purpose character varying(300),
    notes text,
    status character varying(50) DEFAULT 'scheduled'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: case_hearings_hearing_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.case_hearings_hearing_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: case_hearings_hearing_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.case_hearings_hearing_id_seq OWNED BY public.case_hearings.hearing_id;


--
-- Name: case_keywords; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.case_keywords (
    case_id bigint NOT NULL,
    keyword_id bigint NOT NULL,
    relevance_score numeric(5,2) DEFAULT 0 NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_case_keyword_relevance CHECK (((relevance_score >= (0)::numeric) AND (relevance_score <= (100)::numeric)))
);


--
-- Name: case_lawyer_referrals; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.case_lawyer_referrals (
    referral_id bigint NOT NULL,
    case_id bigint NOT NULL,
    lawyer_id bigint NOT NULL,
    organization_id bigint,
    referral_reason text,
    referral_status character varying(50) DEFAULT 'pending'::character varying NOT NULL,
    referred_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: case_lawyer_referrals_referral_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.case_lawyer_referrals_referral_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: case_lawyer_referrals_referral_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.case_lawyer_referrals_referral_id_seq OWNED BY public.case_lawyer_referrals.referral_id;


--
-- Name: case_legal_sections; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.case_legal_sections (
    case_id bigint NOT NULL,
    section_id bigint NOT NULL,
    relevance_score numeric(5,2) DEFAULT 0 NOT NULL,
    explanation text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_case_section_relevance CHECK (((relevance_score >= (0)::numeric) AND (relevance_score <= (100)::numeric)))
);


--
-- Name: case_notes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.case_notes (
    note_id bigint NOT NULL,
    case_id bigint NOT NULL,
    lawyer_id bigint,
    title character varying(300),
    content text NOT NULL,
    is_confidential boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: case_notes_note_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.case_notes_note_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: case_notes_note_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.case_notes_note_id_seq OWNED BY public.case_notes.note_id;


--
-- Name: case_rights; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.case_rights (
    case_id bigint NOT NULL,
    right_id bigint NOT NULL,
    relevance_score numeric(5,2) DEFAULT 0 NOT NULL,
    explanation text,
    identified_by character varying(50) DEFAULT 'system'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_case_right_relevance CHECK (((relevance_score >= (0)::numeric) AND (relevance_score <= (100)::numeric)))
);


--
-- Name: case_statutory_sections; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.case_statutory_sections (
    link_id bigint NOT NULL,
    case_id bigint NOT NULL,
    section_id bigint,
    notes text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: case_statutory_sections_link_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.case_statutory_sections_link_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: case_statutory_sections_link_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.case_statutory_sections_link_id_seq OWNED BY public.case_statutory_sections.link_id;


--
-- Name: case_updates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.case_updates (
    update_id bigint NOT NULL,
    case_id bigint NOT NULL,
    update_type character varying(100),
    update_title character varying(300),
    update_description text NOT NULL,
    status character varying(50),
    updated_by character varying(100),
    update_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_case_update_status CHECK (((status IS NULL) OR ((status)::text = ANY ((ARRAY['active'::character varying, 'pending'::character varying, 'resolved'::character varying, 'closed'::character varying, 'withdrawn'::character varying])::text[]))))
);


--
-- Name: case_updates_update_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.case_updates_update_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: case_updates_update_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.case_updates_update_id_seq OWNED BY public.case_updates.update_id;


--
-- Name: cases; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cases (
    case_id bigint NOT NULL,
    user_id bigint NOT NULL,
    assigned_lawyer_id bigint,
    case_title character varying(300) NOT NULL,
    case_description text,
    case_type character varying(100),
    status character varying(50) DEFAULT 'active'::character varying NOT NULL,
    filing_date date,
    incident_date date,
    location character varying(300),
    police_station character varying(300),
    court_name character varying(300),
    case_number character varying(100),
    cnr_number character varying(50),
    court_stage character varying(100),
    next_hearing_date date,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    opposite_party character varying(300),
    court_source character varying(100) DEFAULT 'eCourts India'::character varying,
    official_case_url text,
    last_verified_at timestamp without time zone,
    external_status character varying(150),
    external_next_hearing_date date
);


--
-- Name: cases_case_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.cases_case_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: cases_case_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.cases_case_id_seq OWNED BY public.cases.case_id;


--
-- Name: complaints; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.complaints (
    complaint_id bigint NOT NULL,
    case_id bigint,
    complainant_name character varying(200) NOT NULL,
    complainant_contact character varying(100),
    complaint_type character varying(150),
    subject character varying(300) NOT NULL,
    description text NOT NULL,
    complaint_date date,
    status character varying(50) DEFAULT 'pending'::character varying NOT NULL,
    priority character varying(50) DEFAULT 'normal'::character varying NOT NULL,
    authority_id bigint,
    resolution text,
    resolved_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: complaints_complaint_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.complaints_complaint_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: complaints_complaint_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.complaints_complaint_id_seq OWNED BY public.complaints.complaint_id;


--
-- Name: constitution_chapters; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.constitution_chapters (
    chapter_id integer NOT NULL,
    part_id integer,
    chapter_number character varying(20),
    title text
);


--
-- Name: constitution_chapters_chapter_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.constitution_chapters_chapter_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: constitution_chapters_chapter_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.constitution_chapters_chapter_id_seq OWNED BY public.constitution_chapters.chapter_id;


--
-- Name: constitution_parts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.constitution_parts (
    part_id integer NOT NULL,
    part_number character varying(20) NOT NULL,
    title text
);


--
-- Name: constitution_parts_part_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.constitution_parts_part_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: constitution_parts_part_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.constitution_parts_part_id_seq OWNED BY public.constitution_parts.part_id;


--
-- Name: evidence_provisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.evidence_provisions (
    evidence_provision_id bigint NOT NULL,
    law_id bigint,
    section_id bigint,
    provision_type character varying(100) NOT NULL,
    rule_statement text NOT NULL,
    statutory_condition text,
    admissibility_criteria jsonb DEFAULT '[]'::jsonb NOT NULL,
    source character varying(255) DEFAULT 'Official Bharatiya Sakshya Adhiniyam, 2023'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: evidence_provisions_evidence_provision_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.evidence_provisions_evidence_provision_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: evidence_provisions_evidence_provision_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.evidence_provisions_evidence_provision_id_seq OWNED BY public.evidence_provisions.evidence_provision_id;


--
-- Name: feedback; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.feedback (
    feedback_id bigint NOT NULL,
    user_id bigint,
    case_id bigint,
    rating integer,
    feedback_text text,
    feedback_type character varying(100),
    status character varying(50) DEFAULT 'new'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_feedback_rating CHECK (((rating IS NULL) OR ((rating >= 1) AND (rating <= 5))))
);


--
-- Name: feedback_feedback_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.feedback_feedback_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: feedback_feedback_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.feedback_feedback_id_seq OWNED BY public.feedback.feedback_id;


--
-- Name: judgment_laws; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.judgment_laws (
    id bigint NOT NULL,
    judgment_id bigint NOT NULL,
    law_id bigint NOT NULL,
    relationship_type character varying(100) DEFAULT 'Mentioned'::character varying NOT NULL
);


--
-- Name: judgment_laws_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.judgment_laws_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: judgment_laws_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.judgment_laws_id_seq OWNED BY public.judgment_laws.id;


--
-- Name: judgment_sections; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.judgment_sections (
    id bigint NOT NULL,
    judgment_id bigint NOT NULL,
    law_id bigint NOT NULL,
    section_id bigint NOT NULL,
    relationship_type character varying(100) DEFAULT 'Interpreted'::character varying NOT NULL,
    relevance character varying(50) DEFAULT 'Direct'::character varying NOT NULL,
    explanation text
);


--
-- Name: judgment_sections_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.judgment_sections_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: judgment_sections_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.judgment_sections_id_seq OWNED BY public.judgment_sections.id;


--
-- Name: judgments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.judgments (
    judgment_id bigint NOT NULL,
    case_title character varying(500) NOT NULL,
    case_number character varying(200),
    court character varying(200) NOT NULL,
    bench character varying(300),
    judgment_date date,
    citation character varying(300),
    judgment_text text,
    headnotes text,
    source_url text,
    source_name character varying(200) DEFAULT 'Supreme Court of India Official Repository'::character varying NOT NULL,
    source_type character varying(100) DEFAULT 'Supreme Court of India'::character varying NOT NULL,
    language character varying(50) DEFAULT 'en'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: judgments_judgment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.judgments_judgment_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: judgments_judgment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.judgments_judgment_id_seq OWNED BY public.judgments.judgment_id;


--
-- Name: keyword_concepts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.keyword_concepts (
    keyword_id bigint NOT NULL,
    concept_id bigint NOT NULL
);


--
-- Name: keyword_mappings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.keyword_mappings (
    mapping_id bigint NOT NULL,
    keyword_id bigint NOT NULL,
    section_id bigint NOT NULL,
    relevance_score numeric(5,2) DEFAULT 0 NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_relevance_score CHECK (((relevance_score >= (0)::numeric) AND (relevance_score <= (100)::numeric)))
);


--
-- Name: keyword_mappings_mapping_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.keyword_mappings_mapping_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: keyword_mappings_mapping_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.keyword_mappings_mapping_id_seq OWNED BY public.keyword_mappings.mapping_id;


--
-- Name: keyword_synonyms; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.keyword_synonyms (
    synonym_id bigint NOT NULL,
    keyword_id bigint NOT NULL,
    synonym character varying(200) NOT NULL,
    language character varying(30) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: keyword_synonyms_synonym_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.keyword_synonyms_synonym_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: keyword_synonyms_synonym_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.keyword_synonyms_synonym_id_seq OWNED BY public.keyword_synonyms.synonym_id;


--
-- Name: keywords; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.keywords (
    keyword_id bigint NOT NULL,
    keyword character varying(200) NOT NULL,
    language character varying(30) DEFAULT 'en'::character varying NOT NULL,
    keyword_type character varying(50),
    description text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: keywords_keyword_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.keywords_keyword_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: keywords_keyword_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.keywords_keyword_id_seq OWNED BY public.keywords.keyword_id;


--
-- Name: law_applicability; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.law_applicability (
    applicability_id bigint NOT NULL,
    law_id bigint NOT NULL,
    state_code character varying(10) NOT NULL,
    applicability_type character varying(30) NOT NULL,
    notes text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT law_applicability_applicability_type_check CHECK (((applicability_type)::text = ANY ((ARRAY['CORE'::character varying, 'RELEVANT'::character varying, 'LIMITED'::character varying])::text[])))
);


--
-- Name: law_applicability_applicability_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.law_applicability_applicability_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: law_applicability_applicability_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.law_applicability_applicability_id_seq OWNED BY public.law_applicability.applicability_id;


--
-- Name: laws; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.laws (
    law_id bigint NOT NULL,
    law_name character varying(500) NOT NULL,
    short_name character varying(300),
    law_type character varying(100),
    description text,
    jurisdiction character varying(100) DEFAULT 'India'::character varying NOT NULL,
    enactment_date date,
    effective_date date,
    source_url text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    law_slug character varying(255),
    year integer,
    source_pdf character varying(255),
    total_pages integer DEFAULT 0,
    enactment_start_page integer DEFAULT 1,
    total_sections_extracted integer DEFAULT 0,
    is_diglot boolean DEFAULT false,
    extraction_status character varying(100) DEFAULT 'staged_from_pdf'::character varying,
    manual_review_required boolean DEFAULT false,
    parser_notes jsonb DEFAULT '[]'::jsonb
);


--
-- Name: laws_law_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.laws_law_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: laws_law_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.laws_law_id_seq OWNED BY public.laws.law_id;


--
-- Name: lawyer_languages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lawyer_languages (
    language_id bigint NOT NULL,
    lawyer_id bigint NOT NULL,
    language character varying(100) NOT NULL
);


--
-- Name: lawyer_languages_language_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lawyer_languages_language_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lawyer_languages_language_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lawyer_languages_language_id_seq OWNED BY public.lawyer_languages.language_id;


--
-- Name: lawyer_locations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lawyer_locations (
    location_id bigint NOT NULL,
    lawyer_id bigint NOT NULL,
    city character varying(100) NOT NULL,
    state character varying(100) NOT NULL,
    district character varying(100),
    pincode character varying(10)
);


--
-- Name: lawyer_locations_location_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lawyer_locations_location_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lawyer_locations_location_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lawyer_locations_location_id_seq OWNED BY public.lawyer_locations.location_id;


--
-- Name: lawyer_specializations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lawyer_specializations (
    specialization_id bigint NOT NULL,
    lawyer_id bigint NOT NULL,
    specialization character varying(150) NOT NULL
);


--
-- Name: lawyer_specializations_specialization_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lawyer_specializations_specialization_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lawyer_specializations_specialization_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lawyer_specializations_specialization_id_seq OWNED BY public.lawyer_specializations.specialization_id;


--
-- Name: lawyers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lawyers (
    lawyer_id bigint NOT NULL,
    user_id bigint NOT NULL,
    bar_council_number character varying(100),
    experience_years integer DEFAULT 0,
    firm_name character varying(200),
    office_address text,
    city character varying(100),
    state character varying(100),
    pincode character varying(10),
    is_verified boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    full_name character varying(255),
    email character varying(255),
    phone character varying(50),
    specialization text,
    court_practice text,
    is_available boolean DEFAULT true,
    bio text
);


--
-- Name: lawyers_lawyer_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lawyers_lawyer_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lawyers_lawyer_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lawyers_lawyer_id_seq OWNED BY public.lawyers.lawyer_id;


--
-- Name: legal_aid_organizations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.legal_aid_organizations (
    organization_id bigint NOT NULL,
    organization_name character varying(250) NOT NULL,
    organization_type character varying(150),
    description text,
    phone character varying(20),
    email character varying(150),
    website text,
    address text,
    city character varying(100),
    state character varying(100),
    pincode character varying(10),
    provides_free_legal_aid boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: legal_aid_organizations_organization_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.legal_aid_organizations_organization_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: legal_aid_organizations_organization_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.legal_aid_organizations_organization_id_seq OWNED BY public.legal_aid_organizations.organization_id;


--
-- Name: legal_concepts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.legal_concepts (
    concept_id bigint NOT NULL,
    concept_name character varying(200) NOT NULL,
    description text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: legal_concepts_concept_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.legal_concepts_concept_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: legal_concepts_concept_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.legal_concepts_concept_id_seq OWNED BY public.legal_concepts.concept_id;


--
-- Name: legal_document_analyses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.legal_document_analyses (
    analysis_id bigint NOT NULL,
    user_id bigint,
    lawyer_id bigint,
    case_id bigint,
    document_name character varying(300) NOT NULL,
    document_type character varying(100) DEFAULT 'Unknown / Unclassified'::character varying,
    file_type character varying(50) DEFAULT 'text'::character varying NOT NULL,
    file_size_bytes bigint DEFAULT 0,
    file_hash_sha256 character varying(64),
    summary text NOT NULL,
    executive_takeaways jsonb DEFAULT '[]'::jsonb,
    structured_entities jsonb DEFAULT '{}'::jsonb,
    structured_clauses jsonb DEFAULT '[]'::jsonb,
    identified_risks jsonb DEFAULT '[]'::jsonb,
    missing_information jsonb DEFAULT '[]'::jsonb,
    action_items jsonb DEFAULT '[]'::jsonb,
    raw_text_excerpt text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: legal_document_analyses_analysis_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.legal_document_analyses_analysis_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: legal_document_analyses_analysis_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.legal_document_analyses_analysis_id_seq OWNED BY public.legal_document_analyses.analysis_id;


--
-- Name: legal_entities; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.legal_entities (
    entity_id integer NOT NULL,
    entity_text text NOT NULL,
    entity_type character varying(100)
);


--
-- Name: legal_entities_entity_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.legal_entities_entity_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: legal_entities_entity_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.legal_entities_entity_id_seq OWNED BY public.legal_entities.entity_id;


--
-- Name: legal_keywords; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.legal_keywords (
    keyword_id integer NOT NULL,
    keyword text NOT NULL
);


--
-- Name: legal_keywords_keyword_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.legal_keywords_keyword_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: legal_keywords_keyword_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.legal_keywords_keyword_id_seq OWNED BY public.legal_keywords.keyword_id;


--
-- Name: legal_lexicon; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.legal_lexicon (
    lexicon_id bigint NOT NULL,
    term_id character varying(150) NOT NULL,
    category character varying(100) NOT NULL,
    term_en character varying(300) NOT NULL,
    term_mr character varying(300) NOT NULL,
    term_hi character varying(300) NOT NULL,
    grammatical_type character varying(50),
    context_usage text,
    official_source character varying(500) NOT NULL,
    verification_status character varying(100) DEFAULT 'verified_authoritative'::character varying NOT NULL,
    aliases_mr jsonb DEFAULT '[]'::jsonb,
    aliases_hi jsonb DEFAULT '[]'::jsonb,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_lexicon_verification_status CHECK (((verification_status)::text = ANY ((ARRAY['verified_authoritative'::character varying, 'provisional_human_review_required'::character varying, 'deprecated'::character varying])::text[])))
);


--
-- Name: legal_lexicon_lexicon_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.legal_lexicon_lexicon_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: legal_lexicon_lexicon_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.legal_lexicon_lexicon_id_seq OWNED BY public.legal_lexicon.lexicon_id;


--
-- Name: legal_procedures; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.legal_procedures (
    procedure_id bigint NOT NULL,
    procedure_name character varying(300) NOT NULL,
    procedure_slug character varying(200) NOT NULL,
    category character varying(150),
    description text,
    governing_law_id bigint,
    governing_section_id bigint,
    jurisdiction character varying(150) DEFAULT 'Central / Maharashtra State'::character varying,
    authority_type character varying(200),
    estimated_processing_days integer DEFAULT 30,
    official_portal_url text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: legal_procedures_procedure_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.legal_procedures_procedure_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: legal_procedures_procedure_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.legal_procedures_procedure_id_seq OWNED BY public.legal_procedures.procedure_id;


--
-- Name: legal_relationships; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.legal_relationships (
    rel_id bigint NOT NULL,
    source_law_id bigint NOT NULL,
    source_section_id bigint NOT NULL,
    target_law_id bigint NOT NULL,
    target_section_id bigint NOT NULL,
    relationship_type character varying(100) NOT NULL,
    confidence_score numeric(5,2) DEFAULT 1.00 NOT NULL,
    explanation text,
    source character varying(255) DEFAULT 'Authoritative Statutory Cross-Reference'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: legal_relationships_rel_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.legal_relationships_rel_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: legal_relationships_rel_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.legal_relationships_rel_id_seq OWNED BY public.legal_relationships.rel_id;


--
-- Name: login_sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.login_sessions (
    session_id bigint NOT NULL,
    user_id bigint NOT NULL,
    session_token text NOT NULL,
    refresh_token text,
    ip_address character varying(50),
    user_agent text,
    device character varying(100),
    browser character varying(100),
    os character varying(100),
    location_city character varying(100),
    location_region character varying(100),
    location_country character varying(100),
    login_method character varying(50) DEFAULT 'password'::character varying NOT NULL,
    is_suspicious boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    expires_at timestamp without time zone NOT NULL,
    revoked_at timestamp without time zone
);


--
-- Name: login_sessions_session_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.login_sessions_session_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: login_sessions_session_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.login_sessions_session_id_seq OWNED BY public.login_sessions.session_id;


--
-- Name: notifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notifications (
    notification_id bigint NOT NULL,
    reminder_id bigint,
    user_id bigint,
    title character varying(300) NOT NULL,
    message text NOT NULL,
    notification_type character varying(100),
    is_read boolean DEFAULT false NOT NULL,
    sent_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: notifications_notification_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.notifications_notification_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: notifications_notification_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.notifications_notification_id_seq OWNED BY public.notifications.notification_id;


--
-- Name: offences; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.offences (
    offence_id bigint NOT NULL,
    law_id bigint,
    section_id bigint,
    offence_name character varying(500) NOT NULL,
    description text,
    section_reference character varying(100),
    cognizable_status character varying(50) DEFAULT 'Cognizable'::character varying,
    bailable_status character varying(50) DEFAULT 'Non-Bailable'::character varying,
    compoundable_status character varying(50) DEFAULT 'Non-Compoundable'::character varying,
    triable_by character varying(150) DEFAULT 'Court of Session'::character varying,
    source character varying(255) DEFAULT 'Official Bharatiya Nyaya Sanhita, 2023'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: offences_offence_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.offences_offence_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: offences_offence_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.offences_offence_id_seq OWNED BY public.offences.offence_id;


--
-- Name: otp_verifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.otp_verifications (
    id bigint NOT NULL,
    user_id bigint,
    target character varying(150) NOT NULL,
    target_type character varying(20) DEFAULT 'email'::character varying NOT NULL,
    otp_hash character varying(255) NOT NULL,
    purpose character varying(50) NOT NULL,
    expires_at timestamp without time zone NOT NULL,
    verified_at timestamp without time zone,
    attempts integer DEFAULT 0 NOT NULL,
    max_attempts integer DEFAULT 5 NOT NULL,
    resend_count integer DEFAULT 0 NOT NULL,
    last_resend_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: otp_verifications_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.otp_verifications_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: otp_verifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.otp_verifications_id_seq OWNED BY public.otp_verifications.id;


--
-- Name: password_resets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.password_resets (
    reset_id bigint NOT NULL,
    user_id bigint NOT NULL,
    reset_token text NOT NULL,
    expires_at timestamp without time zone NOT NULL,
    used_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: password_resets_reset_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.password_resets_reset_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: password_resets_reset_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.password_resets_reset_id_seq OWNED BY public.password_resets.reset_id;


--
-- Name: predecessor_law_mappings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.predecessor_law_mappings (
    mapping_id bigint NOT NULL,
    new_law_id bigint,
    new_section_id bigint,
    new_section_number character varying(50) NOT NULL,
    old_law_name character varying(300) NOT NULL,
    old_section_number character varying(50) NOT NULL,
    correspondence_type character varying(100) DEFAULT 'Modified'::character varying NOT NULL,
    key_changes_summary text,
    source character varying(255) DEFAULT 'Official Comparative Correlation Table'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: predecessor_law_mappings_mapping_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.predecessor_law_mappings_mapping_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: predecessor_law_mappings_mapping_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.predecessor_law_mappings_mapping_id_seq OWNED BY public.predecessor_law_mappings.mapping_id;


--
-- Name: procedure_required_documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.procedure_required_documents (
    doc_req_id bigint NOT NULL,
    procedure_id bigint NOT NULL,
    document_name text NOT NULL,
    document_type text,
    is_mandatory boolean DEFAULT false NOT NULL,
    purpose text,
    preparation_guidance text,
    statutory_reference_id bigint,
    order_index integer DEFAULT 0 NOT NULL
);


--
-- Name: procedure_required_documents_doc_req_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.procedure_required_documents_doc_req_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: procedure_required_documents_doc_req_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.procedure_required_documents_doc_req_id_seq OWNED BY public.procedure_required_documents.doc_req_id;


--
-- Name: punishments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.punishments (
    punishment_id bigint NOT NULL,
    law_id bigint,
    section_id bigint,
    offence_id bigint,
    punishment_type character varying(100) NOT NULL,
    description text NOT NULL,
    minimum_punishment character varying(200),
    maximum_punishment character varying(200),
    fine_details text,
    imprisonment_details text,
    community_service boolean DEFAULT false NOT NULL,
    other_penalty text,
    source character varying(255) DEFAULT 'Official Statutory Source'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: punishments_punishment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.punishments_punishment_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: punishments_punishment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.punishments_punishment_id_seq OWNED BY public.punishments.punishment_id;


--
-- Name: reminders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reminders (
    reminder_id bigint NOT NULL,
    case_id bigint,
    user_id bigint,
    title character varying(300) NOT NULL,
    description text,
    reminder_type character varying(100),
    reminder_date date,
    reminder_time time without time zone,
    status character varying(50) DEFAULT 'pending'::character varying NOT NULL,
    priority character varying(50) DEFAULT 'normal'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    lawyer_id bigint,
    court_name character varying(300),
    judge_name character varying(200),
    notes text
);


--
-- Name: reminders_reminder_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.reminders_reminder_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: reminders_reminder_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.reminders_reminder_id_seq OWNED BY public.reminders.reminder_id;


--
-- Name: rights; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rights (
    right_id bigint NOT NULL,
    right_name character varying(300) NOT NULL,
    description text,
    category character varying(150),
    constitutional_basis text,
    remedy text,
    applicable_to character varying(300),
    language character varying(30) DEFAULT 'en'::character varying NOT NULL,
    source_url text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: rights_right_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rights_right_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rights_right_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rights_right_id_seq OWNED BY public.rights.right_id;


--
-- Name: section_alignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.section_alignments (
    alignment_id bigint NOT NULL,
    section_id bigint NOT NULL,
    section_uid character varying(255) NOT NULL,
    law_id bigint NOT NULL,
    title_en character varying(1000),
    text_en text NOT NULL,
    text_en_sha256 character varying(64) NOT NULL,
    title_mr character varying(1000),
    text_mr text,
    mr_title_status character varying(100) DEFAULT 'translation_unavailable'::character varying NOT NULL,
    mr_body_status character varying(100) DEFAULT 'translation_unavailable'::character varying NOT NULL,
    mr_confidence_score numeric(3,2) DEFAULT 0.00 NOT NULL,
    mr_provenance jsonb,
    title_hi character varying(1000),
    text_hi text,
    hi_title_status character varying(100) DEFAULT 'translation_unavailable'::character varying NOT NULL,
    hi_body_status character varying(100) DEFAULT 'translation_unavailable'::character varying NOT NULL,
    hi_confidence_score numeric(3,2) DEFAULT 0.00 NOT NULL,
    hi_provenance jsonb,
    matched_lexicon_terms jsonb DEFAULT '[]'::jsonb,
    alignment_status character varying(100) DEFAULT 'translation_unavailable'::character varying NOT NULL,
    manual_review_required boolean DEFAULT false NOT NULL,
    review_notes jsonb DEFAULT '[]'::jsonb,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_alignment_status CHECK (((alignment_status)::text = ANY ((ARRAY['aligned_complete'::character varying, 'standard_heading_aligned'::character varying, 'partially_aligned'::character varying, 'translation_unavailable'::character varying, 'requires_human_review'::character varying])::text[]))),
    CONSTRAINT chk_hi_confidence_range CHECK (((hi_confidence_score >= 0.00) AND (hi_confidence_score <= 1.00))),
    CONSTRAINT chk_hi_title_status CHECK (((hi_title_status)::text = ANY ((ARRAY['official_authoritative'::character varying, 'standard_statutory_heading'::character varying, 'official_diglot_available'::character varying, 'draft_translation'::character varying, 'translation_unavailable'::character varying])::text[]))),
    CONSTRAINT chk_mr_confidence_range CHECK (((mr_confidence_score >= 0.00) AND (mr_confidence_score <= 1.00))),
    CONSTRAINT chk_mr_title_status CHECK (((mr_title_status)::text = ANY ((ARRAY['official_authoritative'::character varying, 'standard_statutory_heading'::character varying, 'draft_translation'::character varying, 'translation_unavailable'::character varying])::text[])))
);


--
-- Name: section_alignments_alignment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.section_alignments_alignment_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: section_alignments_alignment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.section_alignments_alignment_id_seq OWNED BY public.section_alignments.alignment_id;


--
-- Name: section_right_mappings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.section_right_mappings (
    section_id bigint NOT NULL,
    right_id bigint NOT NULL,
    relevance_score numeric(5,2) DEFAULT 0 NOT NULL,
    explanation text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_section_right_relevance CHECK (((relevance_score >= (0)::numeric) AND (relevance_score <= (100)::numeric)))
);


--
-- Name: sections; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sections (
    section_id bigint NOT NULL,
    law_id bigint NOT NULL,
    section_number character varying(50) NOT NULL,
    section_title character varying(1000),
    description text,
    full_text text,
    chapter character varying(200),
    part character varying(200),
    source_url text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    section_uid character varying(255),
    chapter_number character varying(100),
    chapter_title character varying(500),
    part_number character varying(100),
    part_title character varying(500),
    source_pdf character varying(255),
    source_page_start integer,
    source_page_end integer,
    jurisdiction character varying(100) DEFAULT 'India'::character varying,
    is_omitted boolean DEFAULT false,
    omission_note text,
    is_definition_section boolean DEFAULT false,
    subsections_count integer DEFAULT 0,
    clauses_count integer DEFAULT 0,
    subclauses_count integer DEFAULT 0,
    has_proviso boolean DEFAULT false,
    has_explanation boolean DEFAULT false,
    has_illustration boolean DEFAULT false,
    has_schedule_ref boolean DEFAULT false,
    extraction_status character varying(100) DEFAULT 'staged_from_pdf'::character varying,
    manual_review_required boolean DEFAULT false,
    parser_notes jsonb DEFAULT '[]'::jsonb,
    text_sha256 character varying(64)
);


--
-- Name: sections_section_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sections_section_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sections_section_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sections_section_id_seq OWNED BY public.sections.section_id;


--
-- Name: security_alerts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.security_alerts (
    alert_id bigint NOT NULL,
    user_id bigint NOT NULL,
    title character varying(255) NOT NULL,
    alert_type character varying(100) NOT NULL,
    severity character varying(20) DEFAULT 'medium'::character varying NOT NULL,
    description text NOT NULL,
    device character varying(100),
    browser character varying(100),
    ip_address character varying(50),
    location character varying(200),
    is_read boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: security_alerts_alert_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.security_alerts_alert_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: security_alerts_alert_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.security_alerts_alert_id_seq OWNED BY public.security_alerts.alert_id;


--
-- Name: statutory_procedures; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.statutory_procedures (
    procedure_id bigint NOT NULL,
    law_id bigint,
    section_id bigint,
    procedure_category character varying(100) NOT NULL,
    title character varying(500) NOT NULL,
    description text,
    statutory_steps jsonb DEFAULT '[]'::jsonb NOT NULL,
    safeguards jsonb DEFAULT '[]'::jsonb NOT NULL,
    timeline_days integer,
    source character varying(255) DEFAULT 'Official Bharatiya Nagarik Suraksha Sanhita, 2023'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: statutory_procedures_procedure_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.statutory_procedures_procedure_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: statutory_procedures_procedure_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.statutory_procedures_procedure_id_seq OWNED BY public.statutory_procedures.procedure_id;


--
-- Name: two_factor_recovery_codes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.two_factor_recovery_codes (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    code_hash character varying(255) NOT NULL,
    used_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: two_factor_recovery_codes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.two_factor_recovery_codes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: two_factor_recovery_codes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.two_factor_recovery_codes_id_seq OWNED BY public.two_factor_recovery_codes.id;


--
-- Name: user_active_cases; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_active_cases (
    user_id bigint NOT NULL,
    case_id bigint,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: user_notifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_notifications (
    notification_id bigint NOT NULL,
    user_id bigint NOT NULL,
    title character varying(300) NOT NULL,
    message text NOT NULL,
    notification_type character varying(50) DEFAULT 'info'::character varying,
    is_read boolean DEFAULT false,
    link_url text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: user_notifications_notification_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_notifications_notification_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_notifications_notification_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_notifications_notification_id_seq OWNED BY public.user_notifications.notification_id;


--
-- Name: user_procedure_trackers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_procedure_trackers (
    tracker_id bigint NOT NULL,
    user_id bigint NOT NULL,
    procedure_id bigint NOT NULL,
    status character varying(50) DEFAULT 'in_progress'::character varying NOT NULL,
    completed_documents jsonb DEFAULT '[]'::jsonb NOT NULL,
    notes text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: user_procedure_trackers_tracker_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_procedure_trackers_tracker_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_procedure_trackers_tracker_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_procedure_trackers_tracker_id_seq OWNED BY public.user_procedure_trackers.tracker_id;


--
-- Name: user_profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_profiles (
    profile_id bigint NOT NULL,
    user_id bigint NOT NULL,
    date_of_birth date,
    address text,
    city character varying(100),
    state character varying(100),
    pincode character varying(10),
    preferred_language character varying(50) DEFAULT 'en'::character varying,
    profile_image_url text,
    occupation character varying(150),
    emergency_contact character varying(100),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: user_profiles_profile_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_profiles_profile_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_profiles_profile_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_profiles_profile_id_seq OWNED BY public.user_profiles.profile_id;


--
-- Name: user_saved_sections; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_saved_sections (
    bookmark_id bigint NOT NULL,
    user_id bigint NOT NULL,
    section_id bigint NOT NULL,
    notes text,
    tag character varying(100) DEFAULT 'General'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: user_saved_sections_bookmark_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_saved_sections_bookmark_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_saved_sections_bookmark_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_saved_sections_bookmark_id_seq OWNED BY public.user_saved_sections.bookmark_id;


--
-- Name: user_search_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_search_history (
    search_id bigint NOT NULL,
    user_id bigint NOT NULL,
    query_text character varying(500) NOT NULL,
    filters jsonb DEFAULT '{}'::jsonb,
    results_count integer DEFAULT 0,
    searched_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: user_search_history_search_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_search_history_search_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_search_history_search_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_search_history_search_id_seq OWNED BY public.user_search_history.search_id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    user_id bigint NOT NULL,
    username character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    password_hash text NOT NULL,
    full_name character varying(200),
    phone character varying(20),
    role character varying(50) DEFAULT 'user'::character varying NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    is_verified boolean DEFAULT false NOT NULL,
    email_verified boolean DEFAULT false NOT NULL,
    phone_verified boolean DEFAULT false NOT NULL,
    account_status character varying(50) DEFAULT 'active'::character varying NOT NULL,
    two_factor_enabled boolean DEFAULT false NOT NULL,
    two_factor_secret text,
    auth_provider character varying(50) DEFAULT 'local'::character varying NOT NULL,
    google_sub character varying(255),
    failed_login_attempts integer DEFAULT 0 NOT NULL,
    locked_until timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_user_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_user_id_seq OWNED BY public.users.user_id;


--
-- Name: video_evidence; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.video_evidence (
    evidence_id bigint NOT NULL,
    user_id bigint NOT NULL,
    conversation_id character varying(64),
    original_filename character varying(255) NOT NULL,
    storage_path text NOT NULL,
    file_size_bytes bigint NOT NULL,
    mime_type character varying(100) NOT NULL,
    media_container character varying(50) NOT NULL,
    file_hash_sha256 character varying(64) NOT NULL,
    duration_seconds numeric(8,2),
    resolution character varying(30),
    fps numeric(6,2),
    has_audio boolean DEFAULT true NOT NULL,
    processing_status character varying(50) DEFAULT 'uploaded'::character varying NOT NULL,
    error_message text,
    retry_count integer DEFAULT 0 NOT NULL,
    metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: video_evidence_evidence_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.video_evidence_evidence_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: video_evidence_evidence_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.video_evidence_evidence_id_seq OWNED BY public.video_evidence.evidence_id;


--
-- Name: video_evidence_reports; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.video_evidence_reports (
    report_id bigint NOT NULL,
    evidence_id bigint NOT NULL,
    summary text NOT NULL,
    chronological_summary jsonb DEFAULT '[]'::jsonb NOT NULL,
    observable_events jsonb DEFAULT '[]'::jsonb NOT NULL,
    visible_physical_marks jsonb DEFAULT '[]'::jsonb NOT NULL,
    user_statements jsonb DEFAULT '[]'::jsonb NOT NULL,
    ai_interpretations jsonb DEFAULT '[]'::jsonb NOT NULL,
    technical_limitations jsonb DEFAULT '[]'::jsonb NOT NULL,
    preservation_guidelines jsonb DEFAULT '[]'::jsonb NOT NULL,
    legal_provisions jsonb DEFAULT '[]'::jsonb NOT NULL,
    status_summary jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: video_evidence_reports_report_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.video_evidence_reports_report_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: video_evidence_reports_report_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.video_evidence_reports_report_id_seq OWNED BY public.video_evidence_reports.report_id;


--
-- Name: video_transcripts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.video_transcripts (
    transcript_id bigint NOT NULL,
    evidence_id bigint NOT NULL,
    segment_index integer NOT NULL,
    start_time numeric(8,2) NOT NULL,
    end_time numeric(8,2) NOT NULL,
    text text NOT NULL,
    speaker character varying(50),
    confidence numeric(4,3),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: video_transcripts_transcript_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.video_transcripts_transcript_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: video_transcripts_transcript_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.video_transcripts_transcript_id_seq OWNED BY public.video_transcripts.transcript_id;


--
-- Name: video_visual_observations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.video_visual_observations (
    observation_id bigint NOT NULL,
    evidence_id bigint NOT NULL,
    timestamp_seconds numeric(8,2) NOT NULL,
    frame_reference text,
    category character varying(50) DEFAULT 'observation'::character varying NOT NULL,
    description text NOT NULL,
    neutral_observation text NOT NULL,
    visible_physical_marks text,
    uncertainty_or_limitation text,
    confidence numeric(4,3),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: video_visual_observations_observation_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.video_visual_observations_observation_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: video_visual_observations_observation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.video_visual_observations_observation_id_seq OWNED BY public.video_visual_observations.observation_id;


--
-- Name: analysis_legal_references ref_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analysis_legal_references ALTER COLUMN ref_id SET DEFAULT nextval('public.analysis_legal_references_ref_id_seq'::regclass);


--
-- Name: article_clauses clause_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.article_clauses ALTER COLUMN clause_id SET DEFAULT nextval('public.article_clauses_clause_id_seq'::regclass);


--
-- Name: articles article_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.articles ALTER COLUMN article_id SET DEFAULT nextval('public.articles_article_id_seq'::regclass);


--
-- Name: audit_logs audit_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs ALTER COLUMN audit_id SET DEFAULT nextval('public.audit_logs_audit_id_seq'::regclass);


--
-- Name: authorities authority_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.authorities ALTER COLUMN authority_id SET DEFAULT nextval('public.authorities_authority_id_seq'::regclass);


--
-- Name: case_authorities case_authority_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_authorities ALTER COLUMN case_authority_id SET DEFAULT nextval('public.case_authorities_case_authority_id_seq'::regclass);


--
-- Name: case_classifications classification_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_classifications ALTER COLUMN classification_id SET DEFAULT nextval('public.case_classifications_classification_id_seq'::regclass);


--
-- Name: case_contexts context_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_contexts ALTER COLUMN context_id SET DEFAULT nextval('public.case_contexts_context_id_seq'::regclass);


--
-- Name: case_documents document_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_documents ALTER COLUMN document_id SET DEFAULT nextval('public.case_documents_document_id_seq'::regclass);


--
-- Name: case_hearings hearing_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_hearings ALTER COLUMN hearing_id SET DEFAULT nextval('public.case_hearings_hearing_id_seq'::regclass);


--
-- Name: case_lawyer_referrals referral_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_lawyer_referrals ALTER COLUMN referral_id SET DEFAULT nextval('public.case_lawyer_referrals_referral_id_seq'::regclass);


--
-- Name: case_notes note_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_notes ALTER COLUMN note_id SET DEFAULT nextval('public.case_notes_note_id_seq'::regclass);


--
-- Name: case_statutory_sections link_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_statutory_sections ALTER COLUMN link_id SET DEFAULT nextval('public.case_statutory_sections_link_id_seq'::regclass);


--
-- Name: case_updates update_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_updates ALTER COLUMN update_id SET DEFAULT nextval('public.case_updates_update_id_seq'::regclass);


--
-- Name: cases case_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cases ALTER COLUMN case_id SET DEFAULT nextval('public.cases_case_id_seq'::regclass);


--
-- Name: complaints complaint_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.complaints ALTER COLUMN complaint_id SET DEFAULT nextval('public.complaints_complaint_id_seq'::regclass);


--
-- Name: constitution_chapters chapter_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.constitution_chapters ALTER COLUMN chapter_id SET DEFAULT nextval('public.constitution_chapters_chapter_id_seq'::regclass);


--
-- Name: constitution_parts part_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.constitution_parts ALTER COLUMN part_id SET DEFAULT nextval('public.constitution_parts_part_id_seq'::regclass);


--
-- Name: evidence_provisions evidence_provision_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evidence_provisions ALTER COLUMN evidence_provision_id SET DEFAULT nextval('public.evidence_provisions_evidence_provision_id_seq'::regclass);


--
-- Name: feedback feedback_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feedback ALTER COLUMN feedback_id SET DEFAULT nextval('public.feedback_feedback_id_seq'::regclass);


--
-- Name: judgment_laws id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judgment_laws ALTER COLUMN id SET DEFAULT nextval('public.judgment_laws_id_seq'::regclass);


--
-- Name: judgment_sections id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judgment_sections ALTER COLUMN id SET DEFAULT nextval('public.judgment_sections_id_seq'::regclass);


--
-- Name: judgments judgment_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judgments ALTER COLUMN judgment_id SET DEFAULT nextval('public.judgments_judgment_id_seq'::regclass);


--
-- Name: keyword_mappings mapping_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.keyword_mappings ALTER COLUMN mapping_id SET DEFAULT nextval('public.keyword_mappings_mapping_id_seq'::regclass);


--
-- Name: keyword_synonyms synonym_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.keyword_synonyms ALTER COLUMN synonym_id SET DEFAULT nextval('public.keyword_synonyms_synonym_id_seq'::regclass);


--
-- Name: keywords keyword_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.keywords ALTER COLUMN keyword_id SET DEFAULT nextval('public.keywords_keyword_id_seq'::regclass);


--
-- Name: law_applicability applicability_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.law_applicability ALTER COLUMN applicability_id SET DEFAULT nextval('public.law_applicability_applicability_id_seq'::regclass);


--
-- Name: laws law_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.laws ALTER COLUMN law_id SET DEFAULT nextval('public.laws_law_id_seq'::regclass);


--
-- Name: lawyer_languages language_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lawyer_languages ALTER COLUMN language_id SET DEFAULT nextval('public.lawyer_languages_language_id_seq'::regclass);


--
-- Name: lawyer_locations location_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lawyer_locations ALTER COLUMN location_id SET DEFAULT nextval('public.lawyer_locations_location_id_seq'::regclass);


--
-- Name: lawyer_specializations specialization_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lawyer_specializations ALTER COLUMN specialization_id SET DEFAULT nextval('public.lawyer_specializations_specialization_id_seq'::regclass);


--
-- Name: lawyers lawyer_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lawyers ALTER COLUMN lawyer_id SET DEFAULT nextval('public.lawyers_lawyer_id_seq'::regclass);


--
-- Name: legal_aid_organizations organization_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_aid_organizations ALTER COLUMN organization_id SET DEFAULT nextval('public.legal_aid_organizations_organization_id_seq'::regclass);


--
-- Name: legal_concepts concept_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_concepts ALTER COLUMN concept_id SET DEFAULT nextval('public.legal_concepts_concept_id_seq'::regclass);


--
-- Name: legal_document_analyses analysis_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_document_analyses ALTER COLUMN analysis_id SET DEFAULT nextval('public.legal_document_analyses_analysis_id_seq'::regclass);


--
-- Name: legal_entities entity_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_entities ALTER COLUMN entity_id SET DEFAULT nextval('public.legal_entities_entity_id_seq'::regclass);


--
-- Name: legal_keywords keyword_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_keywords ALTER COLUMN keyword_id SET DEFAULT nextval('public.legal_keywords_keyword_id_seq'::regclass);


--
-- Name: legal_lexicon lexicon_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_lexicon ALTER COLUMN lexicon_id SET DEFAULT nextval('public.legal_lexicon_lexicon_id_seq'::regclass);


--
-- Name: legal_procedures procedure_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_procedures ALTER COLUMN procedure_id SET DEFAULT nextval('public.legal_procedures_procedure_id_seq'::regclass);


--
-- Name: legal_relationships rel_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_relationships ALTER COLUMN rel_id SET DEFAULT nextval('public.legal_relationships_rel_id_seq'::regclass);


--
-- Name: login_sessions session_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.login_sessions ALTER COLUMN session_id SET DEFAULT nextval('public.login_sessions_session_id_seq'::regclass);


--
-- Name: notifications notification_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications ALTER COLUMN notification_id SET DEFAULT nextval('public.notifications_notification_id_seq'::regclass);


--
-- Name: offences offence_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.offences ALTER COLUMN offence_id SET DEFAULT nextval('public.offences_offence_id_seq'::regclass);


--
-- Name: otp_verifications id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.otp_verifications ALTER COLUMN id SET DEFAULT nextval('public.otp_verifications_id_seq'::regclass);


--
-- Name: password_resets reset_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_resets ALTER COLUMN reset_id SET DEFAULT nextval('public.password_resets_reset_id_seq'::regclass);


--
-- Name: predecessor_law_mappings mapping_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.predecessor_law_mappings ALTER COLUMN mapping_id SET DEFAULT nextval('public.predecessor_law_mappings_mapping_id_seq'::regclass);


--
-- Name: procedure_required_documents doc_req_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.procedure_required_documents ALTER COLUMN doc_req_id SET DEFAULT nextval('public.procedure_required_documents_doc_req_id_seq'::regclass);


--
-- Name: punishments punishment_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.punishments ALTER COLUMN punishment_id SET DEFAULT nextval('public.punishments_punishment_id_seq'::regclass);


--
-- Name: reminders reminder_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reminders ALTER COLUMN reminder_id SET DEFAULT nextval('public.reminders_reminder_id_seq'::regclass);


--
-- Name: rights right_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rights ALTER COLUMN right_id SET DEFAULT nextval('public.rights_right_id_seq'::regclass);


--
-- Name: section_alignments alignment_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.section_alignments ALTER COLUMN alignment_id SET DEFAULT nextval('public.section_alignments_alignment_id_seq'::regclass);


--
-- Name: sections section_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sections ALTER COLUMN section_id SET DEFAULT nextval('public.sections_section_id_seq'::regclass);


--
-- Name: security_alerts alert_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.security_alerts ALTER COLUMN alert_id SET DEFAULT nextval('public.security_alerts_alert_id_seq'::regclass);


--
-- Name: statutory_procedures procedure_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.statutory_procedures ALTER COLUMN procedure_id SET DEFAULT nextval('public.statutory_procedures_procedure_id_seq'::regclass);


--
-- Name: two_factor_recovery_codes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.two_factor_recovery_codes ALTER COLUMN id SET DEFAULT nextval('public.two_factor_recovery_codes_id_seq'::regclass);


--
-- Name: user_notifications notification_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_notifications ALTER COLUMN notification_id SET DEFAULT nextval('public.user_notifications_notification_id_seq'::regclass);


--
-- Name: user_procedure_trackers tracker_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_procedure_trackers ALTER COLUMN tracker_id SET DEFAULT nextval('public.user_procedure_trackers_tracker_id_seq'::regclass);


--
-- Name: user_profiles profile_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_profiles ALTER COLUMN profile_id SET DEFAULT nextval('public.user_profiles_profile_id_seq'::regclass);


--
-- Name: user_saved_sections bookmark_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_saved_sections ALTER COLUMN bookmark_id SET DEFAULT nextval('public.user_saved_sections_bookmark_id_seq'::regclass);


--
-- Name: user_search_history search_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_search_history ALTER COLUMN search_id SET DEFAULT nextval('public.user_search_history_search_id_seq'::regclass);


--
-- Name: users user_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN user_id SET DEFAULT nextval('public.users_user_id_seq'::regclass);


--
-- Name: video_evidence evidence_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.video_evidence ALTER COLUMN evidence_id SET DEFAULT nextval('public.video_evidence_evidence_id_seq'::regclass);


--
-- Name: video_evidence_reports report_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.video_evidence_reports ALTER COLUMN report_id SET DEFAULT nextval('public.video_evidence_reports_report_id_seq'::regclass);


--
-- Name: video_transcripts transcript_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.video_transcripts ALTER COLUMN transcript_id SET DEFAULT nextval('public.video_transcripts_transcript_id_seq'::regclass);


--
-- Name: video_visual_observations observation_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.video_visual_observations ALTER COLUMN observation_id SET DEFAULT nextval('public.video_visual_observations_observation_id_seq'::regclass);


--
-- Name: analysis_legal_references analysis_legal_references_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analysis_legal_references
    ADD CONSTRAINT analysis_legal_references_pkey PRIMARY KEY (ref_id);


--
-- Name: article_clauses article_clauses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.article_clauses
    ADD CONSTRAINT article_clauses_pkey PRIMARY KEY (clause_id);


--
-- Name: article_entities article_entities_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.article_entities
    ADD CONSTRAINT article_entities_pkey PRIMARY KEY (article_id, entity_id);


--
-- Name: article_keywords article_keywords_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.article_keywords
    ADD CONSTRAINT article_keywords_pkey PRIMARY KEY (article_id, keyword_id);


--
-- Name: articles articles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.articles
    ADD CONSTRAINT articles_pkey PRIMARY KEY (article_id);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (audit_id);


--
-- Name: authorities authorities_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.authorities
    ADD CONSTRAINT authorities_pkey PRIMARY KEY (authority_id);


--
-- Name: case_authorities case_authorities_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_authorities
    ADD CONSTRAINT case_authorities_pkey PRIMARY KEY (case_authority_id);


--
-- Name: case_classifications case_classifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_classifications
    ADD CONSTRAINT case_classifications_pkey PRIMARY KEY (classification_id);


--
-- Name: case_contexts case_contexts_case_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_contexts
    ADD CONSTRAINT case_contexts_case_id_key UNIQUE (case_id);


--
-- Name: case_contexts case_contexts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_contexts
    ADD CONSTRAINT case_contexts_pkey PRIMARY KEY (context_id);


--
-- Name: case_documents case_documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_documents
    ADD CONSTRAINT case_documents_pkey PRIMARY KEY (document_id);


--
-- Name: case_hearings case_hearings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_hearings
    ADD CONSTRAINT case_hearings_pkey PRIMARY KEY (hearing_id);


--
-- Name: case_keywords case_keywords_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_keywords
    ADD CONSTRAINT case_keywords_pkey PRIMARY KEY (case_id, keyword_id);


--
-- Name: case_lawyer_referrals case_lawyer_referrals_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_lawyer_referrals
    ADD CONSTRAINT case_lawyer_referrals_pkey PRIMARY KEY (referral_id);


--
-- Name: case_legal_sections case_legal_sections_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_legal_sections
    ADD CONSTRAINT case_legal_sections_pkey PRIMARY KEY (case_id, section_id);


--
-- Name: case_notes case_notes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_notes
    ADD CONSTRAINT case_notes_pkey PRIMARY KEY (note_id);


--
-- Name: case_rights case_rights_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_rights
    ADD CONSTRAINT case_rights_pkey PRIMARY KEY (case_id, right_id);


--
-- Name: case_statutory_sections case_statutory_sections_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_statutory_sections
    ADD CONSTRAINT case_statutory_sections_pkey PRIMARY KEY (link_id);


--
-- Name: case_updates case_updates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_updates
    ADD CONSTRAINT case_updates_pkey PRIMARY KEY (update_id);


--
-- Name: cases cases_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cases
    ADD CONSTRAINT cases_pkey PRIMARY KEY (case_id);


--
-- Name: complaints complaints_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.complaints
    ADD CONSTRAINT complaints_pkey PRIMARY KEY (complaint_id);


--
-- Name: constitution_chapters constitution_chapters_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.constitution_chapters
    ADD CONSTRAINT constitution_chapters_pkey PRIMARY KEY (chapter_id);


--
-- Name: constitution_parts constitution_parts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.constitution_parts
    ADD CONSTRAINT constitution_parts_pkey PRIMARY KEY (part_id);


--
-- Name: evidence_provisions evidence_provisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evidence_provisions
    ADD CONSTRAINT evidence_provisions_pkey PRIMARY KEY (evidence_provision_id);


--
-- Name: feedback feedback_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feedback
    ADD CONSTRAINT feedback_pkey PRIMARY KEY (feedback_id);


--
-- Name: judgment_laws judgment_laws_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judgment_laws
    ADD CONSTRAINT judgment_laws_pkey PRIMARY KEY (id);


--
-- Name: judgment_sections judgment_sections_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judgment_sections
    ADD CONSTRAINT judgment_sections_pkey PRIMARY KEY (id);


--
-- Name: judgments judgments_citation_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judgments
    ADD CONSTRAINT judgments_citation_key UNIQUE (citation);


--
-- Name: judgments judgments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judgments
    ADD CONSTRAINT judgments_pkey PRIMARY KEY (judgment_id);


--
-- Name: keyword_concepts keyword_concepts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.keyword_concepts
    ADD CONSTRAINT keyword_concepts_pkey PRIMARY KEY (keyword_id, concept_id);


--
-- Name: keyword_mappings keyword_mappings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.keyword_mappings
    ADD CONSTRAINT keyword_mappings_pkey PRIMARY KEY (mapping_id);


--
-- Name: keyword_synonyms keyword_synonyms_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.keyword_synonyms
    ADD CONSTRAINT keyword_synonyms_pkey PRIMARY KEY (synonym_id);


--
-- Name: keywords keywords_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.keywords
    ADD CONSTRAINT keywords_pkey PRIMARY KEY (keyword_id);


--
-- Name: law_applicability law_applicability_law_id_state_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.law_applicability
    ADD CONSTRAINT law_applicability_law_id_state_code_key UNIQUE (law_id, state_code);


--
-- Name: law_applicability law_applicability_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.law_applicability
    ADD CONSTRAINT law_applicability_pkey PRIMARY KEY (applicability_id);


--
-- Name: laws laws_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.laws
    ADD CONSTRAINT laws_pkey PRIMARY KEY (law_id);


--
-- Name: lawyer_languages lawyer_languages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lawyer_languages
    ADD CONSTRAINT lawyer_languages_pkey PRIMARY KEY (language_id);


--
-- Name: lawyer_locations lawyer_locations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lawyer_locations
    ADD CONSTRAINT lawyer_locations_pkey PRIMARY KEY (location_id);


--
-- Name: lawyer_specializations lawyer_specializations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lawyer_specializations
    ADD CONSTRAINT lawyer_specializations_pkey PRIMARY KEY (specialization_id);


--
-- Name: lawyers lawyers_bar_council_number_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lawyers
    ADD CONSTRAINT lawyers_bar_council_number_key UNIQUE (bar_council_number);


--
-- Name: lawyers lawyers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lawyers
    ADD CONSTRAINT lawyers_pkey PRIMARY KEY (lawyer_id);


--
-- Name: lawyers lawyers_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lawyers
    ADD CONSTRAINT lawyers_user_id_key UNIQUE (user_id);


--
-- Name: legal_aid_organizations legal_aid_organizations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_aid_organizations
    ADD CONSTRAINT legal_aid_organizations_pkey PRIMARY KEY (organization_id);


--
-- Name: legal_concepts legal_concepts_concept_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_concepts
    ADD CONSTRAINT legal_concepts_concept_name_key UNIQUE (concept_name);


--
-- Name: legal_concepts legal_concepts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_concepts
    ADD CONSTRAINT legal_concepts_pkey PRIMARY KEY (concept_id);


--
-- Name: legal_document_analyses legal_document_analyses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_document_analyses
    ADD CONSTRAINT legal_document_analyses_pkey PRIMARY KEY (analysis_id);


--
-- Name: legal_entities legal_entities_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_entities
    ADD CONSTRAINT legal_entities_pkey PRIMARY KEY (entity_id);


--
-- Name: legal_keywords legal_keywords_keyword_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_keywords
    ADD CONSTRAINT legal_keywords_keyword_key UNIQUE (keyword);


--
-- Name: legal_keywords legal_keywords_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_keywords
    ADD CONSTRAINT legal_keywords_pkey PRIMARY KEY (keyword_id);


--
-- Name: legal_lexicon legal_lexicon_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_lexicon
    ADD CONSTRAINT legal_lexicon_pkey PRIMARY KEY (lexicon_id);


--
-- Name: legal_procedures legal_procedures_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_procedures
    ADD CONSTRAINT legal_procedures_pkey PRIMARY KEY (procedure_id);


--
-- Name: legal_procedures legal_procedures_procedure_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_procedures
    ADD CONSTRAINT legal_procedures_procedure_slug_key UNIQUE (procedure_slug);


--
-- Name: legal_relationships legal_relationships_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_relationships
    ADD CONSTRAINT legal_relationships_pkey PRIMARY KEY (rel_id);


--
-- Name: login_sessions login_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.login_sessions
    ADD CONSTRAINT login_sessions_pkey PRIMARY KEY (session_id);


--
-- Name: login_sessions login_sessions_session_token_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.login_sessions
    ADD CONSTRAINT login_sessions_session_token_key UNIQUE (session_token);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (notification_id);


--
-- Name: offences offences_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.offences
    ADD CONSTRAINT offences_pkey PRIMARY KEY (offence_id);


--
-- Name: otp_verifications otp_verifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.otp_verifications
    ADD CONSTRAINT otp_verifications_pkey PRIMARY KEY (id);


--
-- Name: password_resets password_resets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_resets
    ADD CONSTRAINT password_resets_pkey PRIMARY KEY (reset_id);


--
-- Name: password_resets password_resets_reset_token_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_resets
    ADD CONSTRAINT password_resets_reset_token_key UNIQUE (reset_token);


--
-- Name: predecessor_law_mappings predecessor_law_mappings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.predecessor_law_mappings
    ADD CONSTRAINT predecessor_law_mappings_pkey PRIMARY KEY (mapping_id);


--
-- Name: procedure_required_documents procedure_required_documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.procedure_required_documents
    ADD CONSTRAINT procedure_required_documents_pkey PRIMARY KEY (doc_req_id);


--
-- Name: punishments punishments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.punishments
    ADD CONSTRAINT punishments_pkey PRIMARY KEY (punishment_id);


--
-- Name: reminders reminders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reminders
    ADD CONSTRAINT reminders_pkey PRIMARY KEY (reminder_id);


--
-- Name: rights rights_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rights
    ADD CONSTRAINT rights_pkey PRIMARY KEY (right_id);


--
-- Name: section_alignments section_alignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.section_alignments
    ADD CONSTRAINT section_alignments_pkey PRIMARY KEY (alignment_id);


--
-- Name: section_right_mappings section_right_mappings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.section_right_mappings
    ADD CONSTRAINT section_right_mappings_pkey PRIMARY KEY (section_id, right_id);


--
-- Name: sections sections_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sections
    ADD CONSTRAINT sections_pkey PRIMARY KEY (section_id);


--
-- Name: security_alerts security_alerts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.security_alerts
    ADD CONSTRAINT security_alerts_pkey PRIMARY KEY (alert_id);


--
-- Name: statutory_procedures statutory_procedures_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.statutory_procedures
    ADD CONSTRAINT statutory_procedures_pkey PRIMARY KEY (procedure_id);


--
-- Name: two_factor_recovery_codes two_factor_recovery_codes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.two_factor_recovery_codes
    ADD CONSTRAINT two_factor_recovery_codes_pkey PRIMARY KEY (id);


--
-- Name: authorities uq_authority_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.authorities
    ADD CONSTRAINT uq_authority_name UNIQUE (authority_name);


--
-- Name: case_authorities uq_case_authority; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_authorities
    ADD CONSTRAINT uq_case_authority UNIQUE (case_id, authority_id);


--
-- Name: case_statutory_sections uq_case_section; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_statutory_sections
    ADD CONSTRAINT uq_case_section UNIQUE (case_id, section_id);


--
-- Name: judgment_laws uq_judgment_law; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judgment_laws
    ADD CONSTRAINT uq_judgment_law UNIQUE (judgment_id, law_id);


--
-- Name: judgment_sections uq_judgment_section; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judgment_sections
    ADD CONSTRAINT uq_judgment_section UNIQUE (judgment_id, section_id, relationship_type);


--
-- Name: keywords uq_keyword_language; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.keywords
    ADD CONSTRAINT uq_keyword_language UNIQUE (keyword, language);


--
-- Name: keyword_mappings uq_keyword_section; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.keyword_mappings
    ADD CONSTRAINT uq_keyword_section UNIQUE (keyword_id, section_id);


--
-- Name: keyword_synonyms uq_keyword_synonym; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.keyword_synonyms
    ADD CONSTRAINT uq_keyword_synonym UNIQUE (keyword_id, synonym, language);


--
-- Name: laws uq_law_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.laws
    ADD CONSTRAINT uq_law_name UNIQUE (law_name);


--
-- Name: sections uq_law_section; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sections
    ADD CONSTRAINT uq_law_section UNIQUE (law_id, section_number);


--
-- Name: lawyer_languages uq_lawyer_lang; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lawyer_languages
    ADD CONSTRAINT uq_lawyer_lang UNIQUE (lawyer_id, language);


--
-- Name: lawyer_specializations uq_lawyer_spec; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lawyer_specializations
    ADD CONSTRAINT uq_lawyer_spec UNIQUE (lawyer_id, specialization);


--
-- Name: legal_relationships uq_legal_rel; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_relationships
    ADD CONSTRAINT uq_legal_rel UNIQUE (source_section_id, target_section_id, relationship_type);


--
-- Name: legal_lexicon uq_lexicon_term_id; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_lexicon
    ADD CONSTRAINT uq_lexicon_term_id UNIQUE (term_id);


--
-- Name: predecessor_law_mappings uq_pred_mapping; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.predecessor_law_mappings
    ADD CONSTRAINT uq_pred_mapping UNIQUE (new_law_id, new_section_number, old_law_name, old_section_number);


--
-- Name: rights uq_right_name_language; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rights
    ADD CONSTRAINT uq_right_name_language UNIQUE (right_name, language);


--
-- Name: section_alignments uq_section_alignment_section; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.section_alignments
    ADD CONSTRAINT uq_section_alignment_section UNIQUE (section_id);


--
-- Name: user_procedure_trackers uq_user_procedure; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_procedure_trackers
    ADD CONSTRAINT uq_user_procedure UNIQUE (user_id, procedure_id);


--
-- Name: user_saved_sections uq_user_section_bookmark; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_saved_sections
    ADD CONSTRAINT uq_user_section_bookmark UNIQUE (user_id, section_id);


--
-- Name: user_active_cases user_active_cases_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_active_cases
    ADD CONSTRAINT user_active_cases_pkey PRIMARY KEY (user_id);


--
-- Name: user_notifications user_notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_notifications
    ADD CONSTRAINT user_notifications_pkey PRIMARY KEY (notification_id);


--
-- Name: user_procedure_trackers user_procedure_trackers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_procedure_trackers
    ADD CONSTRAINT user_procedure_trackers_pkey PRIMARY KEY (tracker_id);


--
-- Name: user_profiles user_profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_profiles
    ADD CONSTRAINT user_profiles_pkey PRIMARY KEY (profile_id);


--
-- Name: user_profiles user_profiles_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_profiles
    ADD CONSTRAINT user_profiles_user_id_key UNIQUE (user_id);


--
-- Name: user_saved_sections user_saved_sections_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_saved_sections
    ADD CONSTRAINT user_saved_sections_pkey PRIMARY KEY (bookmark_id);


--
-- Name: user_search_history user_search_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_search_history
    ADD CONSTRAINT user_search_history_pkey PRIMARY KEY (search_id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- Name: video_evidence video_evidence_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.video_evidence
    ADD CONSTRAINT video_evidence_pkey PRIMARY KEY (evidence_id);


--
-- Name: video_evidence_reports video_evidence_reports_evidence_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.video_evidence_reports
    ADD CONSTRAINT video_evidence_reports_evidence_id_key UNIQUE (evidence_id);


--
-- Name: video_evidence_reports video_evidence_reports_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.video_evidence_reports
    ADD CONSTRAINT video_evidence_reports_pkey PRIMARY KEY (report_id);


--
-- Name: video_transcripts video_transcripts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.video_transcripts
    ADD CONSTRAINT video_transcripts_pkey PRIMARY KEY (transcript_id);


--
-- Name: video_visual_observations video_visual_observations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.video_visual_observations
    ADD CONSTRAINT video_visual_observations_pkey PRIMARY KEY (observation_id);


--
-- Name: idx_2fa_recovery_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_2fa_recovery_user ON public.two_factor_recovery_codes USING btree (user_id);


--
-- Name: idx_alr_analysis; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_alr_analysis ON public.analysis_legal_references USING btree (analysis_id);


--
-- Name: idx_alr_law; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_alr_law ON public.analysis_legal_references USING btree (law_id);


--
-- Name: idx_alr_section; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_alr_section ON public.analysis_legal_references USING btree (section_id);


--
-- Name: idx_alr_verified; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_alr_verified ON public.analysis_legal_references USING btree (is_verified_in_db);


--
-- Name: idx_audit_logs_action; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_audit_logs_action ON public.audit_logs USING btree (action);


--
-- Name: idx_audit_logs_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_audit_logs_created ON public.audit_logs USING btree (created_at DESC);


--
-- Name: idx_audit_logs_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_audit_logs_user ON public.audit_logs USING btree (user_id);


--
-- Name: idx_authorities_state; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_authorities_state ON public.authorities USING btree (state);


--
-- Name: idx_authorities_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_authorities_type ON public.authorities USING btree (authority_type);


--
-- Name: idx_case_authorities_authority; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_case_authorities_authority ON public.case_authorities USING btree (authority_id);


--
-- Name: idx_case_authorities_case; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_case_authorities_case ON public.case_authorities USING btree (case_id);


--
-- Name: idx_case_contexts_case; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_case_contexts_case ON public.case_contexts USING btree (case_id);


--
-- Name: idx_case_contexts_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_case_contexts_user ON public.case_contexts USING btree (user_id);


--
-- Name: idx_case_docs_case; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_case_docs_case ON public.case_documents USING btree (case_id);


--
-- Name: idx_case_docs_client; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_case_docs_client ON public.case_documents USING btree (client_id);


--
-- Name: idx_case_hearings_case; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_case_hearings_case ON public.case_hearings USING btree (case_id);


--
-- Name: idx_case_hearings_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_case_hearings_date ON public.case_hearings USING btree (hearing_date);


--
-- Name: idx_case_notes_case; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_case_notes_case ON public.case_notes USING btree (case_id);


--
-- Name: idx_case_sec_case; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_case_sec_case ON public.case_statutory_sections USING btree (case_id);


--
-- Name: idx_case_sec_sec; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_case_sec_sec ON public.case_statutory_sections USING btree (section_id);


--
-- Name: idx_cases_cnr_number; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_cases_cnr_number ON public.cases USING btree (cnr_number);


--
-- Name: idx_cases_lawyer; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_cases_lawyer ON public.cases USING btree (assigned_lawyer_id);


--
-- Name: idx_cases_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_cases_status ON public.cases USING btree (status);


--
-- Name: idx_cases_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_cases_user ON public.cases USING btree (user_id);


--
-- Name: idx_complaints_authority; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_complaints_authority ON public.complaints USING btree (authority_id);


--
-- Name: idx_complaints_case; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_complaints_case ON public.complaints USING btree (case_id);


--
-- Name: idx_complaints_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_complaints_date ON public.complaints USING btree (complaint_date);


--
-- Name: idx_complaints_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_complaints_status ON public.complaints USING btree (status);


--
-- Name: idx_complaints_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_complaints_type ON public.complaints USING btree (complaint_type);


--
-- Name: idx_evid_law; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_evid_law ON public.evidence_provisions USING btree (law_id);


--
-- Name: idx_evid_section; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_evid_section ON public.evidence_provisions USING btree (section_id);


--
-- Name: idx_evid_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_evid_type ON public.evidence_provisions USING btree (provision_type);


--
-- Name: idx_jl_judgment; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jl_judgment ON public.judgment_laws USING btree (judgment_id);


--
-- Name: idx_jl_law; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jl_law ON public.judgment_laws USING btree (law_id);


--
-- Name: idx_js_judgment; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_js_judgment ON public.judgment_sections USING btree (judgment_id);


--
-- Name: idx_js_rel_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_js_rel_type ON public.judgment_sections USING btree (relationship_type);


--
-- Name: idx_js_section; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_js_section ON public.judgment_sections USING btree (section_id);


--
-- Name: idx_judgments_citation; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_judgments_citation ON public.judgments USING btree (citation);


--
-- Name: idx_judgments_court; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_judgments_court ON public.judgments USING btree (court);


--
-- Name: idx_judgments_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_judgments_date ON public.judgments USING btree (judgment_date);


--
-- Name: idx_keyword_mappings_keyword; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_keyword_mappings_keyword ON public.keyword_mappings USING btree (keyword_id);


--
-- Name: idx_keyword_mappings_section; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_keyword_mappings_section ON public.keyword_mappings USING btree (section_id);


--
-- Name: idx_laws_jurisdiction; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_laws_jurisdiction ON public.laws USING btree (jurisdiction);


--
-- Name: idx_laws_slug; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_laws_slug ON public.laws USING btree (law_slug) WHERE (law_slug IS NOT NULL);


--
-- Name: idx_laws_year; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_laws_year ON public.laws USING btree (year);


--
-- Name: idx_lawyers_bar; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_lawyers_bar ON public.lawyers USING btree (bar_council_number);


--
-- Name: idx_lawyers_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_lawyers_user ON public.lawyers USING btree (user_id);


--
-- Name: idx_lda_case; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_lda_case ON public.legal_document_analyses USING btree (case_id);


--
-- Name: idx_lda_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_lda_created ON public.legal_document_analyses USING btree (created_at);


--
-- Name: idx_lda_lawyer; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_lda_lawyer ON public.legal_document_analyses USING btree (lawyer_id);


--
-- Name: idx_lda_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_lda_user ON public.legal_document_analyses USING btree (user_id);


--
-- Name: idx_legal_lexicon_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_legal_lexicon_category ON public.legal_lexicon USING btree (category);


--
-- Name: idx_legal_lexicon_term_en; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_legal_lexicon_term_en ON public.legal_lexicon USING btree (term_en);


--
-- Name: idx_legal_lexicon_term_hi; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_legal_lexicon_term_hi ON public.legal_lexicon USING btree (term_hi);


--
-- Name: idx_legal_lexicon_term_mr; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_legal_lexicon_term_mr ON public.legal_lexicon USING btree (term_mr);


--
-- Name: idx_legal_proc_slug; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_legal_proc_slug ON public.legal_procedures USING btree (procedure_slug);


--
-- Name: idx_login_sessions_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_login_sessions_active ON public.login_sessions USING btree (user_id, revoked_at, expires_at);


--
-- Name: idx_login_sessions_token; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_login_sessions_token ON public.login_sessions USING btree (session_token);


--
-- Name: idx_login_sessions_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_login_sessions_user ON public.login_sessions USING btree (user_id);


--
-- Name: idx_notifications_read; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notifications_read ON public.notifications USING btree (is_read);


--
-- Name: idx_notifications_reminder; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notifications_reminder ON public.notifications USING btree (reminder_id);


--
-- Name: idx_notifications_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notifications_user ON public.notifications USING btree (user_id);


--
-- Name: idx_offences_bailable; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_offences_bailable ON public.offences USING btree (bailable_status);


--
-- Name: idx_offences_law; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_offences_law ON public.offences USING btree (law_id);


--
-- Name: idx_offences_name; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_offences_name ON public.offences USING btree (offence_name);


--
-- Name: idx_offences_section; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_offences_section ON public.offences USING btree (section_id);


--
-- Name: idx_otp_expires; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_otp_expires ON public.otp_verifications USING btree (expires_at);


--
-- Name: idx_otp_target; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_otp_target ON public.otp_verifications USING btree (target, purpose);


--
-- Name: idx_password_resets_token; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_password_resets_token ON public.password_resets USING btree (reset_token);


--
-- Name: idx_prd_procedure; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prd_procedure ON public.procedure_required_documents USING btree (procedure_id);


--
-- Name: idx_pred_new_sec; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pred_new_sec ON public.predecessor_law_mappings USING btree (new_section_id);


--
-- Name: idx_pred_old; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pred_old ON public.predecessor_law_mappings USING btree (old_law_name, old_section_number);


--
-- Name: idx_punishments_law; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_punishments_law ON public.punishments USING btree (law_id);


--
-- Name: idx_punishments_offence; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_punishments_offence ON public.punishments USING btree (offence_id);


--
-- Name: idx_punishments_section; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_punishments_section ON public.punishments USING btree (section_id);


--
-- Name: idx_punishments_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_punishments_type ON public.punishments USING btree (punishment_type);


--
-- Name: idx_rel_source; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_rel_source ON public.legal_relationships USING btree (source_section_id);


--
-- Name: idx_rel_target; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_rel_target ON public.legal_relationships USING btree (target_section_id);


--
-- Name: idx_rel_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_rel_type ON public.legal_relationships USING btree (relationship_type);


--
-- Name: idx_reminders_case; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_reminders_case ON public.reminders USING btree (case_id);


--
-- Name: idx_reminders_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_reminders_date ON public.reminders USING btree (reminder_date);


--
-- Name: idx_reminders_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_reminders_status ON public.reminders USING btree (status);


--
-- Name: idx_reminders_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_reminders_user ON public.reminders USING btree (user_id);


--
-- Name: idx_search_history_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_search_history_date ON public.user_search_history USING btree (searched_at DESC);


--
-- Name: idx_search_history_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_search_history_user ON public.user_search_history USING btree (user_id);


--
-- Name: idx_section_alignments_law_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_section_alignments_law_id ON public.section_alignments USING btree (law_id);


--
-- Name: idx_section_alignments_manual_review; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_section_alignments_manual_review ON public.section_alignments USING btree (manual_review_required);


--
-- Name: idx_section_alignments_section_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_section_alignments_section_id ON public.section_alignments USING btree (section_id);


--
-- Name: idx_section_alignments_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_section_alignments_status ON public.section_alignments USING btree (alignment_status);


--
-- Name: idx_sections_is_omitted; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sections_is_omitted ON public.sections USING btree (is_omitted);


--
-- Name: idx_sections_jurisdiction; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sections_jurisdiction ON public.sections USING btree (jurisdiction);


--
-- Name: idx_sections_law_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sections_law_id ON public.sections USING btree (law_id);


--
-- Name: idx_sections_number; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sections_number ON public.sections USING btree (section_number);


--
-- Name: idx_sections_uid; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_sections_uid ON public.sections USING btree (section_uid) WHERE (section_uid IS NOT NULL);


--
-- Name: idx_security_alerts_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_security_alerts_created ON public.security_alerts USING btree (created_at DESC);


--
-- Name: idx_security_alerts_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_security_alerts_user ON public.security_alerts USING btree (user_id, is_read);


--
-- Name: idx_statutory_proc_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_statutory_proc_category ON public.statutory_procedures USING btree (procedure_category);


--
-- Name: idx_statutory_proc_law; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_statutory_proc_law ON public.statutory_procedures USING btree (law_id);


--
-- Name: idx_statutory_proc_section; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_statutory_proc_section ON public.statutory_procedures USING btree (section_id);


--
-- Name: idx_user_bookmarks_sec; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_bookmarks_sec ON public.user_saved_sections USING btree (section_id);


--
-- Name: idx_user_bookmarks_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_bookmarks_user ON public.user_saved_sections USING btree (user_id);


--
-- Name: idx_user_notifications_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_notifications_user ON public.user_notifications USING btree (user_id, is_read);


--
-- Name: idx_user_proc_tracker_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_proc_tracker_user ON public.user_procedure_trackers USING btree (user_id);


--
-- Name: idx_user_profiles_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_profiles_user ON public.user_profiles USING btree (user_id);


--
-- Name: idx_users_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_email ON public.users USING btree (email);


--
-- Name: idx_users_google_sub; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_google_sub ON public.users USING btree (google_sub);


--
-- Name: idx_users_phone; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_phone ON public.users USING btree (phone);


--
-- Name: idx_users_role; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_role ON public.users USING btree (role);


--
-- Name: idx_video_evidence_conversation_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_video_evidence_conversation_id ON public.video_evidence USING btree (conversation_id);


--
-- Name: idx_video_evidence_hash; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_video_evidence_hash ON public.video_evidence USING btree (file_hash_sha256);


--
-- Name: idx_video_evidence_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_video_evidence_status ON public.video_evidence USING btree (processing_status);


--
-- Name: idx_video_evidence_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_video_evidence_user_id ON public.video_evidence USING btree (user_id);


--
-- Name: idx_video_observations_evidence_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_video_observations_evidence_id ON public.video_visual_observations USING btree (evidence_id);


--
-- Name: idx_video_observations_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_video_observations_time ON public.video_visual_observations USING btree (evidence_id, timestamp_seconds);


--
-- Name: idx_video_reports_evidence_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_video_reports_evidence_id ON public.video_evidence_reports USING btree (evidence_id);


--
-- Name: idx_video_transcripts_evidence_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_video_transcripts_evidence_id ON public.video_transcripts USING btree (evidence_id);


--
-- Name: idx_video_transcripts_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_video_transcripts_time ON public.video_transcripts USING btree (evidence_id, start_time);


--
-- Name: analysis_legal_references analysis_legal_references_analysis_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analysis_legal_references
    ADD CONSTRAINT analysis_legal_references_analysis_id_fkey FOREIGN KEY (analysis_id) REFERENCES public.legal_document_analyses(analysis_id) ON DELETE CASCADE;


--
-- Name: analysis_legal_references analysis_legal_references_law_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analysis_legal_references
    ADD CONSTRAINT analysis_legal_references_law_id_fkey FOREIGN KEY (law_id) REFERENCES public.laws(law_id) ON DELETE SET NULL;


--
-- Name: analysis_legal_references analysis_legal_references_section_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analysis_legal_references
    ADD CONSTRAINT analysis_legal_references_section_id_fkey FOREIGN KEY (section_id) REFERENCES public.sections(section_id) ON DELETE SET NULL;


--
-- Name: article_clauses article_clauses_article_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.article_clauses
    ADD CONSTRAINT article_clauses_article_id_fkey FOREIGN KEY (article_id) REFERENCES public.articles(article_id);


--
-- Name: article_entities article_entities_article_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.article_entities
    ADD CONSTRAINT article_entities_article_id_fkey FOREIGN KEY (article_id) REFERENCES public.articles(article_id);


--
-- Name: article_entities article_entities_entity_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.article_entities
    ADD CONSTRAINT article_entities_entity_id_fkey FOREIGN KEY (entity_id) REFERENCES public.legal_entities(entity_id);


--
-- Name: article_keywords article_keywords_article_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.article_keywords
    ADD CONSTRAINT article_keywords_article_id_fkey FOREIGN KEY (article_id) REFERENCES public.articles(article_id);


--
-- Name: article_keywords article_keywords_keyword_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.article_keywords
    ADD CONSTRAINT article_keywords_keyword_id_fkey FOREIGN KEY (keyword_id) REFERENCES public.legal_keywords(keyword_id);


--
-- Name: articles articles_chapter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.articles
    ADD CONSTRAINT articles_chapter_id_fkey FOREIGN KEY (chapter_id) REFERENCES public.constitution_chapters(chapter_id);


--
-- Name: articles articles_part_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.articles
    ADD CONSTRAINT articles_part_id_fkey FOREIGN KEY (part_id) REFERENCES public.constitution_parts(part_id);


--
-- Name: audit_logs audit_logs_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: case_contexts case_contexts_case_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_contexts
    ADD CONSTRAINT case_contexts_case_id_fkey FOREIGN KEY (case_id) REFERENCES public.cases(case_id) ON DELETE CASCADE;


--
-- Name: case_contexts case_contexts_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_contexts
    ADD CONSTRAINT case_contexts_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: case_documents case_documents_case_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_documents
    ADD CONSTRAINT case_documents_case_id_fkey FOREIGN KEY (case_id) REFERENCES public.cases(case_id) ON DELETE CASCADE;


--
-- Name: case_documents case_documents_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_documents
    ADD CONSTRAINT case_documents_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: case_hearings case_hearings_case_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_hearings
    ADD CONSTRAINT case_hearings_case_id_fkey FOREIGN KEY (case_id) REFERENCES public.cases(case_id) ON DELETE CASCADE;


--
-- Name: case_notes case_notes_case_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_notes
    ADD CONSTRAINT case_notes_case_id_fkey FOREIGN KEY (case_id) REFERENCES public.cases(case_id) ON DELETE CASCADE;


--
-- Name: case_notes case_notes_lawyer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_notes
    ADD CONSTRAINT case_notes_lawyer_id_fkey FOREIGN KEY (lawyer_id) REFERENCES public.lawyers(lawyer_id) ON DELETE CASCADE;


--
-- Name: case_statutory_sections case_statutory_sections_case_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_statutory_sections
    ADD CONSTRAINT case_statutory_sections_case_id_fkey FOREIGN KEY (case_id) REFERENCES public.cases(case_id) ON DELETE CASCADE;


--
-- Name: case_statutory_sections case_statutory_sections_section_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_statutory_sections
    ADD CONSTRAINT case_statutory_sections_section_id_fkey FOREIGN KEY (section_id) REFERENCES public.sections(section_id) ON DELETE CASCADE;


--
-- Name: cases cases_assigned_lawyer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cases
    ADD CONSTRAINT cases_assigned_lawyer_id_fkey FOREIGN KEY (assigned_lawyer_id) REFERENCES public.lawyers(lawyer_id) ON DELETE SET NULL;


--
-- Name: cases cases_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cases
    ADD CONSTRAINT cases_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: constitution_chapters constitution_chapters_part_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.constitution_chapters
    ADD CONSTRAINT constitution_chapters_part_id_fkey FOREIGN KEY (part_id) REFERENCES public.constitution_parts(part_id);


--
-- Name: evidence_provisions evidence_provisions_law_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evidence_provisions
    ADD CONSTRAINT evidence_provisions_law_id_fkey FOREIGN KEY (law_id) REFERENCES public.laws(law_id) ON DELETE CASCADE;


--
-- Name: evidence_provisions evidence_provisions_section_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evidence_provisions
    ADD CONSTRAINT evidence_provisions_section_id_fkey FOREIGN KEY (section_id) REFERENCES public.sections(section_id) ON DELETE CASCADE;


--
-- Name: section_alignments fk_alignment_law; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.section_alignments
    ADD CONSTRAINT fk_alignment_law FOREIGN KEY (law_id) REFERENCES public.laws(law_id) ON DELETE CASCADE;


--
-- Name: section_alignments fk_alignment_section; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.section_alignments
    ADD CONSTRAINT fk_alignment_section FOREIGN KEY (section_id) REFERENCES public.sections(section_id) ON DELETE CASCADE;


--
-- Name: case_authorities fk_case_authority_authority; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_authorities
    ADD CONSTRAINT fk_case_authority_authority FOREIGN KEY (authority_id) REFERENCES public.authorities(authority_id) ON DELETE CASCADE;


--
-- Name: case_authorities fk_case_authority_case; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_authorities
    ADD CONSTRAINT fk_case_authority_case FOREIGN KEY (case_id) REFERENCES public.cases(case_id) ON DELETE CASCADE;


--
-- Name: case_classifications fk_case_classification_case; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_classifications
    ADD CONSTRAINT fk_case_classification_case FOREIGN KEY (case_id) REFERENCES public.cases(case_id) ON DELETE CASCADE;


--
-- Name: case_keywords fk_case_keyword_case; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_keywords
    ADD CONSTRAINT fk_case_keyword_case FOREIGN KEY (case_id) REFERENCES public.cases(case_id) ON DELETE CASCADE;


--
-- Name: case_keywords fk_case_keyword_keyword; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_keywords
    ADD CONSTRAINT fk_case_keyword_keyword FOREIGN KEY (keyword_id) REFERENCES public.keywords(keyword_id) ON DELETE CASCADE;


--
-- Name: case_legal_sections fk_case_legal_section_case; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_legal_sections
    ADD CONSTRAINT fk_case_legal_section_case FOREIGN KEY (case_id) REFERENCES public.cases(case_id) ON DELETE CASCADE;


--
-- Name: case_legal_sections fk_case_legal_section_section; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_legal_sections
    ADD CONSTRAINT fk_case_legal_section_section FOREIGN KEY (section_id) REFERENCES public.sections(section_id) ON DELETE CASCADE;


--
-- Name: case_rights fk_case_right_case; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_rights
    ADD CONSTRAINT fk_case_right_case FOREIGN KEY (case_id) REFERENCES public.cases(case_id) ON DELETE CASCADE;


--
-- Name: case_rights fk_case_right_right; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_rights
    ADD CONSTRAINT fk_case_right_right FOREIGN KEY (right_id) REFERENCES public.rights(right_id) ON DELETE CASCADE;


--
-- Name: case_updates fk_case_update_case; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_updates
    ADD CONSTRAINT fk_case_update_case FOREIGN KEY (case_id) REFERENCES public.cases(case_id) ON DELETE CASCADE;


--
-- Name: complaints fk_complaint_authority; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.complaints
    ADD CONSTRAINT fk_complaint_authority FOREIGN KEY (authority_id) REFERENCES public.authorities(authority_id) ON DELETE SET NULL;


--
-- Name: complaints fk_complaint_case; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.complaints
    ADD CONSTRAINT fk_complaint_case FOREIGN KEY (case_id) REFERENCES public.cases(case_id) ON DELETE SET NULL;


--
-- Name: feedback fk_feedback_case; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feedback
    ADD CONSTRAINT fk_feedback_case FOREIGN KEY (case_id) REFERENCES public.cases(case_id) ON DELETE SET NULL;


--
-- Name: keyword_concepts fk_keyword_concept_concept; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.keyword_concepts
    ADD CONSTRAINT fk_keyword_concept_concept FOREIGN KEY (concept_id) REFERENCES public.legal_concepts(concept_id) ON DELETE CASCADE;


--
-- Name: keyword_concepts fk_keyword_concept_keyword; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.keyword_concepts
    ADD CONSTRAINT fk_keyword_concept_keyword FOREIGN KEY (keyword_id) REFERENCES public.keywords(keyword_id) ON DELETE CASCADE;


--
-- Name: keyword_mappings fk_keyword_mapping_keyword; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.keyword_mappings
    ADD CONSTRAINT fk_keyword_mapping_keyword FOREIGN KEY (keyword_id) REFERENCES public.keywords(keyword_id) ON DELETE CASCADE;


--
-- Name: keyword_mappings fk_keyword_mapping_section; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.keyword_mappings
    ADD CONSTRAINT fk_keyword_mapping_section FOREIGN KEY (section_id) REFERENCES public.sections(section_id) ON DELETE CASCADE;


--
-- Name: keyword_synonyms fk_keyword_synonym_keyword; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.keyword_synonyms
    ADD CONSTRAINT fk_keyword_synonym_keyword FOREIGN KEY (keyword_id) REFERENCES public.keywords(keyword_id) ON DELETE CASCADE;


--
-- Name: notifications fk_notification_reminder; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT fk_notification_reminder FOREIGN KEY (reminder_id) REFERENCES public.reminders(reminder_id) ON DELETE CASCADE;


--
-- Name: case_lawyer_referrals fk_referral_case; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_lawyer_referrals
    ADD CONSTRAINT fk_referral_case FOREIGN KEY (case_id) REFERENCES public.cases(case_id) ON DELETE CASCADE;


--
-- Name: case_lawyer_referrals fk_referral_lawyer; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_lawyer_referrals
    ADD CONSTRAINT fk_referral_lawyer FOREIGN KEY (lawyer_id) REFERENCES public.lawyers(lawyer_id) ON DELETE CASCADE;


--
-- Name: case_lawyer_referrals fk_referral_organization; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_lawyer_referrals
    ADD CONSTRAINT fk_referral_organization FOREIGN KEY (organization_id) REFERENCES public.legal_aid_organizations(organization_id) ON DELETE SET NULL;


--
-- Name: reminders fk_reminder_case; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reminders
    ADD CONSTRAINT fk_reminder_case FOREIGN KEY (case_id) REFERENCES public.cases(case_id) ON DELETE CASCADE;


--
-- Name: section_right_mappings fk_section_right_right; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.section_right_mappings
    ADD CONSTRAINT fk_section_right_right FOREIGN KEY (right_id) REFERENCES public.rights(right_id) ON DELETE CASCADE;


--
-- Name: section_right_mappings fk_section_right_section; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.section_right_mappings
    ADD CONSTRAINT fk_section_right_section FOREIGN KEY (section_id) REFERENCES public.sections(section_id) ON DELETE CASCADE;


--
-- Name: sections fk_sections_law; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sections
    ADD CONSTRAINT fk_sections_law FOREIGN KEY (law_id) REFERENCES public.laws(law_id) ON DELETE CASCADE;


--
-- Name: judgment_laws judgment_laws_judgment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judgment_laws
    ADD CONSTRAINT judgment_laws_judgment_id_fkey FOREIGN KEY (judgment_id) REFERENCES public.judgments(judgment_id) ON DELETE CASCADE;


--
-- Name: judgment_laws judgment_laws_law_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judgment_laws
    ADD CONSTRAINT judgment_laws_law_id_fkey FOREIGN KEY (law_id) REFERENCES public.laws(law_id) ON DELETE CASCADE;


--
-- Name: judgment_sections judgment_sections_judgment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judgment_sections
    ADD CONSTRAINT judgment_sections_judgment_id_fkey FOREIGN KEY (judgment_id) REFERENCES public.judgments(judgment_id) ON DELETE CASCADE;


--
-- Name: judgment_sections judgment_sections_law_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judgment_sections
    ADD CONSTRAINT judgment_sections_law_id_fkey FOREIGN KEY (law_id) REFERENCES public.laws(law_id) ON DELETE CASCADE;


--
-- Name: judgment_sections judgment_sections_section_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judgment_sections
    ADD CONSTRAINT judgment_sections_section_id_fkey FOREIGN KEY (section_id) REFERENCES public.sections(section_id) ON DELETE CASCADE;


--
-- Name: law_applicability law_applicability_law_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.law_applicability
    ADD CONSTRAINT law_applicability_law_id_fkey FOREIGN KEY (law_id) REFERENCES public.laws(law_id) ON DELETE CASCADE;


--
-- Name: lawyer_languages lawyer_languages_lawyer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lawyer_languages
    ADD CONSTRAINT lawyer_languages_lawyer_id_fkey FOREIGN KEY (lawyer_id) REFERENCES public.lawyers(lawyer_id) ON DELETE CASCADE;


--
-- Name: lawyer_locations lawyer_locations_lawyer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lawyer_locations
    ADD CONSTRAINT lawyer_locations_lawyer_id_fkey FOREIGN KEY (lawyer_id) REFERENCES public.lawyers(lawyer_id) ON DELETE CASCADE;


--
-- Name: lawyer_specializations lawyer_specializations_lawyer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lawyer_specializations
    ADD CONSTRAINT lawyer_specializations_lawyer_id_fkey FOREIGN KEY (lawyer_id) REFERENCES public.lawyers(lawyer_id) ON DELETE CASCADE;


--
-- Name: lawyers lawyers_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lawyers
    ADD CONSTRAINT lawyers_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: legal_document_analyses legal_document_analyses_case_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_document_analyses
    ADD CONSTRAINT legal_document_analyses_case_id_fkey FOREIGN KEY (case_id) REFERENCES public.cases(case_id) ON DELETE SET NULL;


--
-- Name: legal_document_analyses legal_document_analyses_lawyer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_document_analyses
    ADD CONSTRAINT legal_document_analyses_lawyer_id_fkey FOREIGN KEY (lawyer_id) REFERENCES public.lawyers(lawyer_id) ON DELETE SET NULL;


--
-- Name: legal_document_analyses legal_document_analyses_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_document_analyses
    ADD CONSTRAINT legal_document_analyses_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: legal_relationships legal_relationships_source_law_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_relationships
    ADD CONSTRAINT legal_relationships_source_law_id_fkey FOREIGN KEY (source_law_id) REFERENCES public.laws(law_id) ON DELETE CASCADE;


--
-- Name: legal_relationships legal_relationships_source_section_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_relationships
    ADD CONSTRAINT legal_relationships_source_section_id_fkey FOREIGN KEY (source_section_id) REFERENCES public.sections(section_id) ON DELETE CASCADE;


--
-- Name: legal_relationships legal_relationships_target_law_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_relationships
    ADD CONSTRAINT legal_relationships_target_law_id_fkey FOREIGN KEY (target_law_id) REFERENCES public.laws(law_id) ON DELETE CASCADE;


--
-- Name: legal_relationships legal_relationships_target_section_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.legal_relationships
    ADD CONSTRAINT legal_relationships_target_section_id_fkey FOREIGN KEY (target_section_id) REFERENCES public.sections(section_id) ON DELETE CASCADE;


--
-- Name: login_sessions login_sessions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.login_sessions
    ADD CONSTRAINT login_sessions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: offences offences_law_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.offences
    ADD CONSTRAINT offences_law_id_fkey FOREIGN KEY (law_id) REFERENCES public.laws(law_id) ON DELETE CASCADE;


--
-- Name: offences offences_section_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.offences
    ADD CONSTRAINT offences_section_id_fkey FOREIGN KEY (section_id) REFERENCES public.sections(section_id) ON DELETE CASCADE;


--
-- Name: otp_verifications otp_verifications_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.otp_verifications
    ADD CONSTRAINT otp_verifications_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: password_resets password_resets_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_resets
    ADD CONSTRAINT password_resets_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: predecessor_law_mappings predecessor_law_mappings_new_law_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.predecessor_law_mappings
    ADD CONSTRAINT predecessor_law_mappings_new_law_id_fkey FOREIGN KEY (new_law_id) REFERENCES public.laws(law_id) ON DELETE CASCADE;


--
-- Name: predecessor_law_mappings predecessor_law_mappings_new_section_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.predecessor_law_mappings
    ADD CONSTRAINT predecessor_law_mappings_new_section_id_fkey FOREIGN KEY (new_section_id) REFERENCES public.sections(section_id) ON DELETE CASCADE;


--
-- Name: punishments punishments_law_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.punishments
    ADD CONSTRAINT punishments_law_id_fkey FOREIGN KEY (law_id) REFERENCES public.laws(law_id) ON DELETE CASCADE;


--
-- Name: punishments punishments_offence_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.punishments
    ADD CONSTRAINT punishments_offence_id_fkey FOREIGN KEY (offence_id) REFERENCES public.offences(offence_id) ON DELETE SET NULL;


--
-- Name: punishments punishments_section_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.punishments
    ADD CONSTRAINT punishments_section_id_fkey FOREIGN KEY (section_id) REFERENCES public.sections(section_id) ON DELETE CASCADE;


--
-- Name: security_alerts security_alerts_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.security_alerts
    ADD CONSTRAINT security_alerts_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: statutory_procedures statutory_procedures_law_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.statutory_procedures
    ADD CONSTRAINT statutory_procedures_law_id_fkey FOREIGN KEY (law_id) REFERENCES public.laws(law_id) ON DELETE CASCADE;


--
-- Name: statutory_procedures statutory_procedures_section_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.statutory_procedures
    ADD CONSTRAINT statutory_procedures_section_id_fkey FOREIGN KEY (section_id) REFERENCES public.sections(section_id) ON DELETE CASCADE;


--
-- Name: two_factor_recovery_codes two_factor_recovery_codes_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.two_factor_recovery_codes
    ADD CONSTRAINT two_factor_recovery_codes_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: user_active_cases user_active_cases_case_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_active_cases
    ADD CONSTRAINT user_active_cases_case_id_fkey FOREIGN KEY (case_id) REFERENCES public.cases(case_id) ON DELETE CASCADE;


--
-- Name: user_active_cases user_active_cases_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_active_cases
    ADD CONSTRAINT user_active_cases_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: user_notifications user_notifications_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_notifications
    ADD CONSTRAINT user_notifications_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: user_procedure_trackers user_procedure_trackers_procedure_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_procedure_trackers
    ADD CONSTRAINT user_procedure_trackers_procedure_id_fkey FOREIGN KEY (procedure_id) REFERENCES public.legal_procedures(procedure_id) ON DELETE CASCADE;


--
-- Name: user_procedure_trackers user_procedure_trackers_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_procedure_trackers
    ADD CONSTRAINT user_procedure_trackers_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: user_profiles user_profiles_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_profiles
    ADD CONSTRAINT user_profiles_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: user_saved_sections user_saved_sections_section_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_saved_sections
    ADD CONSTRAINT user_saved_sections_section_id_fkey FOREIGN KEY (section_id) REFERENCES public.sections(section_id) ON DELETE CASCADE;


--
-- Name: user_saved_sections user_saved_sections_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_saved_sections
    ADD CONSTRAINT user_saved_sections_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: user_search_history user_search_history_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_search_history
    ADD CONSTRAINT user_search_history_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: video_evidence_reports video_evidence_reports_evidence_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.video_evidence_reports
    ADD CONSTRAINT video_evidence_reports_evidence_id_fkey FOREIGN KEY (evidence_id) REFERENCES public.video_evidence(evidence_id) ON DELETE CASCADE;


--
-- Name: video_evidence video_evidence_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.video_evidence
    ADD CONSTRAINT video_evidence_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: video_transcripts video_transcripts_evidence_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.video_transcripts
    ADD CONSTRAINT video_transcripts_evidence_id_fkey FOREIGN KEY (evidence_id) REFERENCES public.video_evidence(evidence_id) ON DELETE CASCADE;


--
-- Name: video_visual_observations video_visual_observations_evidence_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.video_visual_observations
    ADD CONSTRAINT video_visual_observations_evidence_id_fkey FOREIGN KEY (evidence_id) REFERENCES public.video_evidence(evidence_id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict uhUt0SA9s5zbgk6fCuDxxzZHRrdYLL3AKgK03MjF6fnErzx3ZMWBHs7sxlK29cZ

