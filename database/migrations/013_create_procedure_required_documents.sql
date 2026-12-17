-- ============================================================
-- Migration 013: Create procedure_required_documents
-- ============================================================
-- This table is queried by CitizenService.list_procedures /
-- get_procedure_detail and DocumentationService, and is seeded by
-- 008_expand_legal_procedures_phase12.sql (which DELETEs/INSERTs
-- into it) — but no migration in the repository ever CREATEd it.
-- Without this, /api/citizen/procedures and the documentation
-- checklist endpoints return HTTP 500 and 008_expand cannot run.
--
-- Columns reconstructed from documentation_service SELECTs and the
-- 008_expand INSERT column list. No foreign keys added: the seed
-- data references section ids that may not exist locally, and the
-- code only performs LEFT JOINs.
-- ============================================================

CREATE TABLE IF NOT EXISTS procedure_required_documents (
    doc_req_id BIGSERIAL PRIMARY KEY,
    procedure_id BIGINT NOT NULL,
    document_name TEXT NOT NULL,
    document_type TEXT,
    is_mandatory BOOLEAN NOT NULL DEFAULT FALSE,
    purpose TEXT,
    preparation_guidance TEXT,
    statutory_reference_id BIGINT,
    order_index INTEGER NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS idx_prd_procedure ON procedure_required_documents (procedure_id);
