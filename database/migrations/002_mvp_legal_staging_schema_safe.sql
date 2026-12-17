-- =============================================================================
-- VIDHIK LEGAL PLATFORM - SAFE DATABASE MIGRATION 002
-- Maharashtra MVP & Multilingual Legal Dataset Staging Schema (Hardened)
-- =============================================================================
-- Migration Strategy: Fully Idempotent, Non-Destructive, Zero-Downtime Safe DDL
-- Features:
--   1. Ensures tables 'laws', 'sections', 'legal_lexicon', 'section_alignments' exist.
--   2. Safely widens column lengths to prevent string truncation on long titles.
--   3. Adds all telemetry, structural, provenance, and multilingual columns.
--   4. Creates idempotent constraints and performance indexes.
--   5. Guaranteed safe on both fresh installations and existing databases.
-- =============================================================================

BEGIN;

-- =============================================================================
-- 1. BASE TABLE CREATION / VERIFICATION ('laws')
-- =============================================================================
CREATE TABLE IF NOT EXISTS laws (
    law_id BIGSERIAL PRIMARY KEY,
    law_name VARCHAR(500) NOT NULL,
    short_name VARCHAR(255),
    law_type VARCHAR(100),
    description TEXT,
    jurisdiction VARCHAR(100) NOT NULL DEFAULT 'India',
    enactment_date DATE,
    effective_date DATE,
    source_url TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Safe Column Widening for Pre-Existing Installations
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'laws' AND column_name = 'law_name' AND character_maximum_length < 500
    ) THEN
        ALTER TABLE laws ALTER COLUMN law_name TYPE VARCHAR(500);
    END IF;
    
    IF EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'laws' AND column_name = 'short_name' AND character_maximum_length < 255
    ) THEN
        ALTER TABLE laws ALTER COLUMN short_name TYPE VARCHAR(255);
    END IF;
END $$;

-- Add Staging & Telemetry Columns
ALTER TABLE laws ADD COLUMN IF NOT EXISTS law_slug VARCHAR(255);
ALTER TABLE laws ADD COLUMN IF NOT EXISTS year INT;
ALTER TABLE laws ADD COLUMN IF NOT EXISTS source_pdf VARCHAR(255);
ALTER TABLE laws ADD COLUMN IF NOT EXISTS total_pages INT DEFAULT 0;
ALTER TABLE laws ADD COLUMN IF NOT EXISTS enactment_start_page INT DEFAULT 1;
ALTER TABLE laws ADD COLUMN IF NOT EXISTS total_sections_extracted INT DEFAULT 0;
ALTER TABLE laws ADD COLUMN IF NOT EXISTS is_diglot BOOLEAN DEFAULT FALSE;
ALTER TABLE laws ADD COLUMN IF NOT EXISTS extraction_status VARCHAR(100) DEFAULT 'staged_from_pdf';
ALTER TABLE laws ADD COLUMN IF NOT EXISTS manual_review_required BOOLEAN DEFAULT FALSE;
ALTER TABLE laws ADD COLUMN IF NOT EXISTS parser_notes JSONB DEFAULT '[]'::jsonb;

-- Idempotent Unique Constraint on law_name
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'uq_law_name'
    ) THEN
        ALTER TABLE laws ADD CONSTRAINT uq_law_name UNIQUE (law_name);
    END IF;
END $$;

-- Indexes on laws
CREATE UNIQUE INDEX IF NOT EXISTS idx_laws_slug ON laws(law_slug) WHERE law_slug IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_laws_jurisdiction ON laws(jurisdiction);
CREATE INDEX IF NOT EXISTS idx_laws_year ON laws(year);


-- =============================================================================
-- 2. BASE TABLE CREATION / VERIFICATION ('sections')
-- =============================================================================
CREATE TABLE IF NOT EXISTS sections (
    section_id BIGSERIAL PRIMARY KEY,
    law_id BIGINT NOT NULL,
    section_number VARCHAR(50) NOT NULL,
    section_title VARCHAR(1000),
    description TEXT,
    full_text TEXT,
    chapter VARCHAR(200),
    part VARCHAR(200),
    source_url TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Safe Column Widening for Pre-Existing Installations
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'sections' AND column_name = 'section_title' AND character_maximum_length < 1000
    ) THEN
        ALTER TABLE sections ALTER COLUMN section_title TYPE VARCHAR(1000);
    END IF;
END $$;

-- Foreign Key to laws
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_sections_law'
    ) THEN
        ALTER TABLE sections 
        ADD CONSTRAINT fk_sections_law 
        FOREIGN KEY (law_id) REFERENCES laws(law_id) ON DELETE CASCADE;
    END IF;
END $$;

-- Unique constraint on (law_id, section_number)
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'uq_law_section'
    ) THEN
        ALTER TABLE sections 
        ADD CONSTRAINT uq_law_section UNIQUE (law_id, section_number);
    END IF;
END $$;

-- Add Staging, Structural, Provenance & Integrity Columns
ALTER TABLE sections ADD COLUMN IF NOT EXISTS section_uid VARCHAR(255);
ALTER TABLE sections ADD COLUMN IF NOT EXISTS chapter_number VARCHAR(100);
ALTER TABLE sections ADD COLUMN IF NOT EXISTS chapter_title VARCHAR(500);
ALTER TABLE sections ADD COLUMN IF NOT EXISTS part_number VARCHAR(100);
ALTER TABLE sections ADD COLUMN IF NOT EXISTS part_title VARCHAR(500);
ALTER TABLE sections ADD COLUMN IF NOT EXISTS source_pdf VARCHAR(255);
ALTER TABLE sections ADD COLUMN IF NOT EXISTS source_page_start INT;
ALTER TABLE sections ADD COLUMN IF NOT EXISTS source_page_end INT;
ALTER TABLE sections ADD COLUMN IF NOT EXISTS jurisdiction VARCHAR(100) DEFAULT 'India';
ALTER TABLE sections ADD COLUMN IF NOT EXISTS is_omitted BOOLEAN DEFAULT FALSE;
ALTER TABLE sections ADD COLUMN IF NOT EXISTS omission_note TEXT;
ALTER TABLE sections ADD COLUMN IF NOT EXISTS is_definition_section BOOLEAN DEFAULT FALSE;
ALTER TABLE sections ADD COLUMN IF NOT EXISTS subsections_count INT DEFAULT 0;
ALTER TABLE sections ADD COLUMN IF NOT EXISTS clauses_count INT DEFAULT 0;
ALTER TABLE sections ADD COLUMN IF NOT EXISTS subclauses_count INT DEFAULT 0;
ALTER TABLE sections ADD COLUMN IF NOT EXISTS has_proviso BOOLEAN DEFAULT FALSE;
ALTER TABLE sections ADD COLUMN IF NOT EXISTS has_explanation BOOLEAN DEFAULT FALSE;
ALTER TABLE sections ADD COLUMN IF NOT EXISTS has_illustration BOOLEAN DEFAULT FALSE;
ALTER TABLE sections ADD COLUMN IF NOT EXISTS has_schedule_ref BOOLEAN DEFAULT FALSE;
ALTER TABLE sections ADD COLUMN IF NOT EXISTS extraction_status VARCHAR(100) DEFAULT 'staged_from_pdf';
ALTER TABLE sections ADD COLUMN IF NOT EXISTS manual_review_required BOOLEAN DEFAULT FALSE;
ALTER TABLE sections ADD COLUMN IF NOT EXISTS parser_notes JSONB DEFAULT '[]'::jsonb;
ALTER TABLE sections ADD COLUMN IF NOT EXISTS text_sha256 VARCHAR(64);

-- Indexes on sections
CREATE UNIQUE INDEX IF NOT EXISTS idx_sections_uid ON sections(section_uid) WHERE section_uid IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_sections_law_id ON sections(law_id);
CREATE INDEX IF NOT EXISTS idx_sections_number ON sections(section_number);
CREATE INDEX IF NOT EXISTS idx_sections_jurisdiction ON sections(jurisdiction);
CREATE INDEX IF NOT EXISTS idx_sections_is_omitted ON sections(is_omitted);


-- =============================================================================
-- 3. CREATE 'legal_lexicon' TABLE (Controlled Trilingual Legal Terminology)
-- =============================================================================
CREATE TABLE IF NOT EXISTS legal_lexicon (
    lexicon_id BIGSERIAL PRIMARY KEY,
    term_id VARCHAR(150) NOT NULL,
    category VARCHAR(100) NOT NULL,
    term_en VARCHAR(300) NOT NULL,
    term_mr VARCHAR(300) NOT NULL,
    term_hi VARCHAR(300) NOT NULL,
    grammatical_type VARCHAR(50),
    context_usage TEXT,
    official_source VARCHAR(500) NOT NULL,
    verification_status VARCHAR(100) NOT NULL DEFAULT 'verified_authoritative',
    aliases_mr JSONB DEFAULT '[]'::jsonb,
    aliases_hi JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Idempotent Constraints on legal_lexicon
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'uq_lexicon_term_id'
    ) THEN
        ALTER TABLE legal_lexicon ADD CONSTRAINT uq_lexicon_term_id UNIQUE (term_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'chk_lexicon_verification_status'
    ) THEN
        ALTER TABLE legal_lexicon ADD CONSTRAINT chk_lexicon_verification_status 
        CHECK (verification_status IN ('verified_authoritative', 'provisional_human_review_required', 'deprecated'));
    END IF;
END $$;

CREATE INDEX IF NOT EXISTS idx_legal_lexicon_category ON legal_lexicon(category);
CREATE INDEX IF NOT EXISTS idx_legal_lexicon_term_en ON legal_lexicon(term_en);
CREATE INDEX IF NOT EXISTS idx_legal_lexicon_term_mr ON legal_lexicon(term_mr);
CREATE INDEX IF NOT EXISTS idx_legal_lexicon_term_hi ON legal_lexicon(term_hi);


-- =============================================================================
-- 4. CREATE 'section_alignments' TABLE (Section-Level Multilingual Alignment)
-- =============================================================================
CREATE TABLE IF NOT EXISTS section_alignments (
    alignment_id BIGSERIAL PRIMARY KEY,
    section_id BIGINT NOT NULL,
    section_uid VARCHAR(255) NOT NULL,
    law_id BIGINT NOT NULL,
    
    -- Original English Text Integrity
    title_en VARCHAR(1000),
    text_en TEXT NOT NULL,
    text_en_sha256 VARCHAR(64) NOT NULL,
    
    -- Marathi Alignment Layer
    title_mr VARCHAR(1000),
    text_mr TEXT,
    mr_title_status VARCHAR(100) NOT NULL DEFAULT 'translation_unavailable',
    mr_body_status VARCHAR(100) NOT NULL DEFAULT 'translation_unavailable',
    mr_confidence_score NUMERIC(3,2) NOT NULL DEFAULT 0.00,
    mr_provenance JSONB,
    
    -- Hindi Alignment Layer
    title_hi VARCHAR(1000),
    text_hi TEXT,
    hi_title_status VARCHAR(100) NOT NULL DEFAULT 'translation_unavailable',
    hi_body_status VARCHAR(100) NOT NULL DEFAULT 'translation_unavailable',
    hi_confidence_score NUMERIC(3,2) NOT NULL DEFAULT 0.00,
    hi_provenance JSONB,
    
    -- Terminology Links & Review Telemetry
    matched_lexicon_terms JSONB DEFAULT '[]'::jsonb,
    alignment_status VARCHAR(100) NOT NULL DEFAULT 'translation_unavailable',
    manual_review_required BOOLEAN NOT NULL DEFAULT FALSE,
    review_notes JSONB DEFAULT '[]'::jsonb,
    
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Idempotent Constraints on section_alignments
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_alignment_section'
    ) THEN
        ALTER TABLE section_alignments 
        ADD CONSTRAINT fk_alignment_section 
        FOREIGN KEY (section_id) REFERENCES sections(section_id) ON DELETE CASCADE;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_alignment_law'
    ) THEN
        ALTER TABLE section_alignments 
        ADD CONSTRAINT fk_alignment_law 
        FOREIGN KEY (law_id) REFERENCES laws(law_id) ON DELETE CASCADE;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'uq_section_alignment_section'
    ) THEN
        ALTER TABLE section_alignments 
        ADD CONSTRAINT uq_section_alignment_section UNIQUE (section_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'chk_mr_confidence_range'
    ) THEN
        ALTER TABLE section_alignments 
        ADD CONSTRAINT chk_mr_confidence_range 
        CHECK (mr_confidence_score BETWEEN 0.00 AND 1.00);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'chk_hi_confidence_range'
    ) THEN
        ALTER TABLE section_alignments 
        ADD CONSTRAINT chk_hi_confidence_range 
        CHECK (hi_confidence_score BETWEEN 0.00 AND 1.00);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'chk_mr_title_status'
    ) THEN
        ALTER TABLE section_alignments 
        ADD CONSTRAINT chk_mr_title_status 
        CHECK (mr_title_status IN (
            'official_authoritative', 'standard_statutory_heading', 'draft_translation', 'translation_unavailable'
        ));
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'chk_hi_title_status'
    ) THEN
        ALTER TABLE section_alignments 
        ADD CONSTRAINT chk_hi_title_status 
        CHECK (hi_title_status IN (
            'official_authoritative', 'standard_statutory_heading', 'official_diglot_available', 'draft_translation', 'translation_unavailable'
        ));
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'chk_alignment_status'
    ) THEN
        ALTER TABLE section_alignments 
        ADD CONSTRAINT chk_alignment_status 
        CHECK (alignment_status IN (
            'aligned_complete', 'standard_heading_aligned', 'partially_aligned', 'translation_unavailable', 'requires_human_review'
        ));
    END IF;
END $$;

-- Indexes on section_alignments
CREATE INDEX IF NOT EXISTS idx_section_alignments_section_id ON section_alignments(section_id);
CREATE INDEX IF NOT EXISTS idx_section_alignments_law_id ON section_alignments(law_id);
CREATE INDEX IF NOT EXISTS idx_section_alignments_status ON section_alignments(alignment_status);
CREATE INDEX IF NOT EXISTS idx_section_alignments_manual_review ON section_alignments(manual_review_required);

COMMIT;
