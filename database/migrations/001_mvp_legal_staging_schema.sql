-- =============================================================================
-- VIDHIK LEGAL PLATFORM - DATABASE MIGRATION 001
-- Maharashtra MVP & Multilingual Legal Dataset Staging Schema
-- =============================================================================
-- Architecture: Non-destructive extension of existing tables + new multilingual tables.
-- Safe Execution: Uses IF NOT EXISTS, ADD COLUMN IF NOT EXISTS, and idempotent constraints.
-- Strict Policy: Preserves all existing tables, foreign keys, and application schemas.
-- =============================================================================

-- 1. EXTEND 'laws' TABLE
-- -----------------------------------------------------------------------------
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
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_law_name UNIQUE (law_name)
);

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

CREATE UNIQUE INDEX IF NOT EXISTS idx_laws_slug ON laws(law_slug) WHERE law_slug IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_laws_jurisdiction ON laws(jurisdiction);
CREATE INDEX IF NOT EXISTS idx_laws_year ON laws(year);


-- 2. EXTEND 'sections' TABLE
-- -----------------------------------------------------------------------------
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
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_sections_law
        FOREIGN KEY (law_id)
        REFERENCES laws(law_id)
        ON DELETE CASCADE,
    CONSTRAINT uq_law_section
        UNIQUE (law_id, section_number)
);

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

CREATE UNIQUE INDEX IF NOT EXISTS idx_sections_uid ON sections(section_uid) WHERE section_uid IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_sections_law_id ON sections(law_id);
CREATE INDEX IF NOT EXISTS idx_sections_number ON sections(section_number);
CREATE INDEX IF NOT EXISTS idx_sections_jurisdiction ON sections(jurisdiction);
CREATE INDEX IF NOT EXISTS idx_sections_is_omitted ON sections(is_omitted);


-- 3. CREATE 'legal_lexicon' TABLE (Controlled Trilingual Legal Terminology)
-- -----------------------------------------------------------------------------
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
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_lexicon_term_id UNIQUE (term_id),
    CONSTRAINT chk_lexicon_verification_status CHECK (
        verification_status IN ('verified_authoritative', 'provisional_human_review_required', 'deprecated')
    )
);

CREATE INDEX IF NOT EXISTS idx_legal_lexicon_category ON legal_lexicon(category);
CREATE INDEX IF NOT EXISTS idx_legal_lexicon_term_en ON legal_lexicon(term_en);
CREATE INDEX IF NOT EXISTS idx_legal_lexicon_term_mr ON legal_lexicon(term_mr);
CREATE INDEX IF NOT EXISTS idx_legal_lexicon_term_hi ON legal_lexicon(term_hi);


-- 4. CREATE 'section_alignments' TABLE (Section-Level Multilingual Alignment)
-- -----------------------------------------------------------------------------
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
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_alignment_section
        FOREIGN KEY (section_id)
        REFERENCES sections(section_id)
        ON DELETE CASCADE,
        
    CONSTRAINT fk_alignment_law
        FOREIGN KEY (law_id)
        REFERENCES laws(law_id)
        ON DELETE CASCADE,
        
    CONSTRAINT uq_section_alignment_section
        UNIQUE (section_id),
        
    CONSTRAINT chk_mr_confidence_range
        CHECK (mr_confidence_score BETWEEN 0.00 AND 1.00),
        
    CONSTRAINT chk_hi_confidence_range
        CHECK (hi_confidence_score BETWEEN 0.00 AND 1.00),
        
    CONSTRAINT chk_mr_title_status
        CHECK (mr_title_status IN (
            'official_authoritative', 'standard_statutory_heading', 'draft_translation', 'translation_unavailable'
        )),
        
    CONSTRAINT chk_hi_title_status
        CHECK (hi_title_status IN (
            'official_authoritative', 'standard_statutory_heading', 'official_diglot_available', 'draft_translation', 'translation_unavailable'
        )),
        
    CONSTRAINT chk_alignment_status
        CHECK (alignment_status IN (
            'aligned_complete', 'standard_heading_aligned', 'partially_aligned', 'translation_unavailable', 'requires_human_review'
        ))
);

CREATE INDEX IF NOT EXISTS idx_section_alignments_section_id ON section_alignments(section_id);
CREATE INDEX IF NOT EXISTS idx_section_alignments_law_id ON section_alignments(law_id);
CREATE INDEX IF NOT EXISTS idx_section_alignments_status ON section_alignments(alignment_status);
CREATE INDEX IF NOT EXISTS idx_section_alignments_manual_review ON section_alignments(manual_review_required);
