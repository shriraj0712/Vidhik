-- ====================================================================
-- VIDHIK LEGAL PLATFORM - PRODUCTION AUTHENTICATION & SECURITY SCHEMA
-- Migration 011: Enterprise Auth, Mandatory 2FA, OTP, Sessions, Alerts
-- ====================================================================
-- Idempotent, non-destructive, and backward-compatible.
-- ====================================================================

BEGIN;

-- 1. USERS TABLE
CREATE TABLE IF NOT EXISTS users (
    user_id BIGSERIAL PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    full_name VARCHAR(200),
    phone VARCHAR(20),
    role VARCHAR(50) NOT NULL DEFAULT 'user',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    email_verified BOOLEAN NOT NULL DEFAULT FALSE,
    phone_verified BOOLEAN NOT NULL DEFAULT FALSE,
    account_status VARCHAR(50) NOT NULL DEFAULT 'active',
    two_factor_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    two_factor_secret TEXT,
    auth_provider VARCHAR(50) NOT NULL DEFAULT 'local',
    google_sub VARCHAR(255),
    failed_login_attempts INT NOT NULL DEFAULT 0,
    locked_until TIMESTAMP,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Ensure all columns exist on users if table already existed
ALTER TABLE users ADD COLUMN IF NOT EXISTS full_name VARCHAR(200);
ALTER TABLE users ADD COLUMN IF NOT EXISTS phone VARCHAR(20);
ALTER TABLE users ADD COLUMN IF NOT EXISTS role VARCHAR(50) NOT NULL DEFAULT 'user';
ALTER TABLE users ADD COLUMN IF NOT EXISTS is_active BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE users ADD COLUMN IF NOT EXISTS is_verified BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE users ADD COLUMN IF NOT EXISTS email_verified BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE users ADD COLUMN IF NOT EXISTS phone_verified BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE users ADD COLUMN IF NOT EXISTS account_status VARCHAR(50) NOT NULL DEFAULT 'active';
ALTER TABLE users ADD COLUMN IF NOT EXISTS two_factor_enabled BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE users ADD COLUMN IF NOT EXISTS two_factor_secret TEXT;
ALTER TABLE users ADD COLUMN IF NOT EXISTS auth_provider VARCHAR(50) NOT NULL DEFAULT 'local';
ALTER TABLE users ADD COLUMN IF NOT EXISTS google_sub VARCHAR(255);
ALTER TABLE users ADD COLUMN IF NOT EXISTS failed_login_attempts INT NOT NULL DEFAULT 0;
ALTER TABLE users ADD COLUMN IF NOT EXISTS locked_until TIMESTAMP;
ALTER TABLE users ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP;

CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_phone ON users(phone);
CREATE INDEX IF NOT EXISTS idx_users_google_sub ON users(google_sub);
CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);

-- 2. USER PROFILES TABLE
CREATE TABLE IF NOT EXISTS user_profiles (
    profile_id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL UNIQUE REFERENCES users(user_id) ON DELETE CASCADE,
    date_of_birth DATE,
    address TEXT,
    city VARCHAR(100),
    state VARCHAR(100),
    pincode VARCHAR(10),
    preferred_language VARCHAR(50) DEFAULT 'en',
    profile_image_url TEXT,
    occupation VARCHAR(150),
    emergency_contact VARCHAR(100),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_user_profiles_user ON user_profiles(user_id);

-- 3. OTP VERIFICATIONS TABLE
CREATE TABLE IF NOT EXISTS otp_verifications (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT REFERENCES users(user_id) ON DELETE CASCADE,
    target VARCHAR(150) NOT NULL,
    target_type VARCHAR(20) NOT NULL DEFAULT 'email',
    otp_hash VARCHAR(255) NOT NULL,
    purpose VARCHAR(50) NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    verified_at TIMESTAMP,
    attempts INT NOT NULL DEFAULT 0,
    max_attempts INT NOT NULL DEFAULT 5,
    resend_count INT NOT NULL DEFAULT 0,
    last_resend_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_otp_target ON otp_verifications(target, purpose);
CREATE INDEX IF NOT EXISTS idx_otp_expires ON otp_verifications(expires_at);

-- 4. TWO-FACTOR RECOVERY CODES TABLE
CREATE TABLE IF NOT EXISTS two_factor_recovery_codes (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    code_hash VARCHAR(255) NOT NULL,
    used_at TIMESTAMP,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_2fa_recovery_user ON two_factor_recovery_codes(user_id);

-- 5. LOGIN SESSIONS TABLE (ENHANCED)
CREATE TABLE IF NOT EXISTS login_sessions (
    session_id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    session_token TEXT NOT NULL UNIQUE,
    refresh_token TEXT,
    ip_address VARCHAR(50),
    user_agent TEXT,
    device VARCHAR(100),
    browser VARCHAR(100),
    os VARCHAR(100),
    location_city VARCHAR(100),
    location_region VARCHAR(100),
    location_country VARCHAR(100),
    login_method VARCHAR(50) NOT NULL DEFAULT 'password',
    is_suspicious BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP NOT NULL,
    revoked_at TIMESTAMP
);

-- Ensure enhanced columns exist if login_sessions already existed
ALTER TABLE login_sessions ADD COLUMN IF NOT EXISTS refresh_token TEXT;
ALTER TABLE login_sessions ADD COLUMN IF NOT EXISTS device VARCHAR(100);
ALTER TABLE login_sessions ADD COLUMN IF NOT EXISTS browser VARCHAR(100);
ALTER TABLE login_sessions ADD COLUMN IF NOT EXISTS os VARCHAR(100);
ALTER TABLE login_sessions ADD COLUMN IF NOT EXISTS location_city VARCHAR(100);
ALTER TABLE login_sessions ADD COLUMN IF NOT EXISTS location_region VARCHAR(100);
ALTER TABLE login_sessions ADD COLUMN IF NOT EXISTS location_country VARCHAR(100);
ALTER TABLE login_sessions ADD COLUMN IF NOT EXISTS login_method VARCHAR(50) NOT NULL DEFAULT 'password';
ALTER TABLE login_sessions ADD COLUMN IF NOT EXISTS is_suspicious BOOLEAN NOT NULL DEFAULT FALSE;

CREATE INDEX IF NOT EXISTS idx_login_sessions_user ON login_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_login_sessions_token ON login_sessions(session_token);
CREATE INDEX IF NOT EXISTS idx_login_sessions_active ON login_sessions(user_id, revoked_at, expires_at);

-- 6. SECURITY ALERTS TABLE
CREATE TABLE IF NOT EXISTS security_alerts (
    alert_id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    alert_type VARCHAR(100) NOT NULL,
    severity VARCHAR(20) NOT NULL DEFAULT 'medium',
    description TEXT NOT NULL,
    device VARCHAR(100),
    browser VARCHAR(100),
    ip_address VARCHAR(50),
    location VARCHAR(200),
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_security_alerts_user ON security_alerts(user_id, is_read);
CREATE INDEX IF NOT EXISTS idx_security_alerts_created ON security_alerts(created_at DESC);

-- 7. AUDIT LOGS / SECURITY EVENTS TABLE
CREATE TABLE IF NOT EXISTS audit_logs (
    audit_id BIGSERIAL PRIMARY KEY,
    user_id BIGINT REFERENCES users(user_id) ON DELETE SET NULL,
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(100),
    entity_id BIGINT,
    description TEXT,
    ip_address VARCHAR(50),
    user_agent TEXT,
    location VARCHAR(200),
    metadata JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE audit_logs ADD COLUMN IF NOT EXISTS location VARCHAR(200);
ALTER TABLE audit_logs ADD COLUMN IF NOT EXISTS metadata JSONB DEFAULT '{}'::jsonb;

CREATE INDEX IF NOT EXISTS idx_audit_logs_user ON audit_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_audit_logs_action ON audit_logs(action);
CREATE INDEX IF NOT EXISTS idx_audit_logs_created ON audit_logs(created_at DESC);

-- 8. PASSWORD RESETS TABLE
CREATE TABLE IF NOT EXISTS password_resets (
    reset_id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    reset_token TEXT NOT NULL UNIQUE,
    expires_at TIMESTAMP NOT NULL,
    used_at TIMESTAMP,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_password_resets_token ON password_resets(reset_token);

-- 9. LAWYERS TABLE
CREATE TABLE IF NOT EXISTS lawyers (
    lawyer_id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL UNIQUE REFERENCES users(user_id) ON DELETE CASCADE,
    bar_council_number VARCHAR(100) UNIQUE,
    experience_years INT DEFAULT 0,
    firm_name VARCHAR(200),
    office_address TEXT,
    city VARCHAR(100),
    state VARCHAR(100),
    pincode VARCHAR(10),
    is_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_lawyers_user ON lawyers(user_id);
CREATE INDEX IF NOT EXISTS idx_lawyers_bar ON lawyers(bar_council_number);

-- 10. CASES TABLE
CREATE TABLE IF NOT EXISTS cases (
    case_id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    assigned_lawyer_id BIGINT REFERENCES lawyers(lawyer_id) ON DELETE SET NULL,
    case_title VARCHAR(300) NOT NULL,
    case_description TEXT,
    case_type VARCHAR(100),
    status VARCHAR(50) NOT NULL DEFAULT 'active',
    filing_date DATE,
    incident_date DATE,
    location VARCHAR(300),
    police_station VARCHAR(300),
    court_name VARCHAR(300),
    case_number VARCHAR(100),
    cnr_number VARCHAR(50),
    court_stage VARCHAR(100),
    next_hearing_date DATE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE cases ADD COLUMN IF NOT EXISTS assigned_lawyer_id BIGINT REFERENCES lawyers(lawyer_id) ON DELETE SET NULL;
ALTER TABLE cases ADD COLUMN IF NOT EXISTS cnr_number VARCHAR(50);
ALTER TABLE cases ADD COLUMN IF NOT EXISTS court_stage VARCHAR(100);
ALTER TABLE cases ADD COLUMN IF NOT EXISTS next_hearing_date DATE;

CREATE INDEX IF NOT EXISTS idx_cases_user ON cases(user_id);
CREATE INDEX IF NOT EXISTS idx_cases_lawyer ON cases(assigned_lawyer_id);
CREATE INDEX IF NOT EXISTS idx_cases_status ON cases(status);

-- 11. CASE DOCUMENTS TABLE
CREATE TABLE IF NOT EXISTS case_documents (
    document_id BIGSERIAL PRIMARY KEY,
    case_id BIGINT NOT NULL REFERENCES cases(case_id) ON DELETE CASCADE,
    client_id BIGINT REFERENCES users(user_id) ON DELETE SET NULL,
    title VARCHAR(300) NOT NULL,
    document_type VARCHAR(100),
    file_path TEXT,
    file_size BIGINT DEFAULT 0,
    mime_type VARCHAR(100),
    notes TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE case_documents ADD COLUMN IF NOT EXISTS client_id BIGINT REFERENCES users(user_id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_case_docs_case ON case_documents(case_id);
CREATE INDEX IF NOT EXISTS idx_case_docs_client ON case_documents(client_id);

-- 12. CASE HEARINGS TABLE
CREATE TABLE IF NOT EXISTS case_hearings (
    hearing_id BIGSERIAL PRIMARY KEY,
    case_id BIGINT NOT NULL REFERENCES cases(case_id) ON DELETE CASCADE,
    hearing_date DATE NOT NULL,
    hearing_time TIME,
    court_name VARCHAR(300),
    court_hall VARCHAR(100),
    judge_name VARCHAR(200),
    purpose VARCHAR(300),
    notes TEXT,
    status VARCHAR(50) NOT NULL DEFAULT 'scheduled',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_case_hearings_case ON case_hearings(case_id);
CREATE INDEX IF NOT EXISTS idx_case_hearings_date ON case_hearings(hearing_date);

-- 13. CASE NOTES TABLE
CREATE TABLE IF NOT EXISTS case_notes (
    note_id BIGSERIAL PRIMARY KEY,
    case_id BIGINT NOT NULL REFERENCES cases(case_id) ON DELETE CASCADE,
    lawyer_id BIGINT REFERENCES lawyers(lawyer_id) ON DELETE CASCADE,
    title VARCHAR(300),
    content TEXT NOT NULL,
    is_confidential BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_case_notes_case ON case_notes(case_id);

-- 14. CASE STATUTORY SECTIONS TABLE
CREATE TABLE IF NOT EXISTS case_statutory_sections (
    link_id BIGSERIAL PRIMARY KEY,
    case_id BIGINT NOT NULL REFERENCES cases(case_id) ON DELETE CASCADE,
    section_id BIGINT REFERENCES sections(section_id) ON DELETE CASCADE,
    notes TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_case_section UNIQUE(case_id, section_id)
);

CREATE INDEX IF NOT EXISTS idx_case_sec_case ON case_statutory_sections(case_id);
CREATE INDEX IF NOT EXISTS idx_case_sec_sec ON case_statutory_sections(section_id);

-- 15. CITIZEN NOTIFICATIONS TABLE
CREATE TABLE IF NOT EXISTS user_notifications (
    notification_id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    title VARCHAR(300) NOT NULL,
    message TEXT NOT NULL,
    notification_type VARCHAR(50) DEFAULT 'info',
    is_read BOOLEAN DEFAULT FALSE,
    link_url TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_user_notifications_user ON user_notifications(user_id, is_read);

-- 16. LEGAL PROCEDURES TABLE
CREATE TABLE IF NOT EXISTS legal_procedures (
    procedure_id BIGSERIAL PRIMARY KEY,
    procedure_name VARCHAR(300) NOT NULL,
    procedure_slug VARCHAR(200) NOT NULL UNIQUE,
    category VARCHAR(150),
    description TEXT,
    governing_law_id BIGINT,
    governing_section_id BIGINT,
    jurisdiction VARCHAR(150) DEFAULT 'Central / Maharashtra State',
    authority_type VARCHAR(200),
    estimated_processing_days INT DEFAULT 30,
    official_portal_url TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_legal_proc_slug ON legal_procedures(procedure_slug);

COMMIT;

