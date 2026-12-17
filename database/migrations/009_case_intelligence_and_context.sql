-- ====================================================================
-- VIDHIK LEGAL PLATFORM - CASE INTELLIGENCE & CONTEXT MIGRATION 009
-- ====================================================================

BEGIN;

-- 1. Lawyer columns extension
ALTER TABLE lawyers ADD COLUMN IF NOT EXISTS full_name VARCHAR(255);
ALTER TABLE lawyers ADD COLUMN IF NOT EXISTS email VARCHAR(255);
ALTER TABLE lawyers ADD COLUMN IF NOT EXISTS phone VARCHAR(50);
ALTER TABLE lawyers ADD COLUMN IF NOT EXISTS specialization TEXT;
ALTER TABLE lawyers ADD COLUMN IF NOT EXISTS court_practice TEXT;
ALTER TABLE lawyers ADD COLUMN IF NOT EXISTS is_available BOOLEAN DEFAULT TRUE;

-- 1b. Cases columns extension
ALTER TABLE cases ADD COLUMN IF NOT EXISTS opposite_party VARCHAR(300);

-- 2. Lawyer auxiliary tables
CREATE TABLE IF NOT EXISTS lawyer_specializations (
    specialization_id BIGSERIAL PRIMARY KEY,
    lawyer_id BIGINT NOT NULL REFERENCES lawyers(lawyer_id) ON DELETE CASCADE,
    specialization VARCHAR(150) NOT NULL,
    CONSTRAINT uq_lawyer_spec UNIQUE (lawyer_id, specialization)
);

CREATE TABLE IF NOT EXISTS lawyer_locations (
    location_id BIGSERIAL PRIMARY KEY,
    lawyer_id BIGINT NOT NULL REFERENCES lawyers(lawyer_id) ON DELETE CASCADE,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    district VARCHAR(100),
    pincode VARCHAR(10)
);

CREATE TABLE IF NOT EXISTS lawyer_languages (
    language_id BIGSERIAL PRIMARY KEY,
    lawyer_id BIGINT NOT NULL REFERENCES lawyers(lawyer_id) ON DELETE CASCADE,
    language VARCHAR(100) NOT NULL,
    CONSTRAINT uq_lawyer_lang UNIQUE (lawyer_id, language)
);

-- 3. Case Context and Active Case tables
CREATE TABLE IF NOT EXISTS case_contexts (
    context_id BIGSERIAL PRIMARY KEY,
    case_id BIGINT UNIQUE NOT NULL REFERENCES cases(case_id) ON DELETE CASCADE,
    user_id BIGINT REFERENCES users(user_id) ON DELETE SET NULL,
    title VARCHAR(255),
    original_description TEXT,
    normalized_description TEXT,
    situation_summary TEXT,
    extracted_facts JSONB,
    identified_issues JSONB,
    uncertain_facts JSONB,
    missing_information JSONB,
    case_category VARCHAR(150),
    legal_domain VARCHAR(150),
    jurisdiction VARCHAR(150),
    urgency VARCHAR(50),
    emotional_indicators JSONB,
    legal_matches JSONB,
    ranked_provisions JSONB,
    recommended_authorities JSONB,
    recommended_lawyers JSONB,
    recommended_actions JSONB,
    required_documents JSONB,
    further_procedure JSONB,
    status VARCHAR(50) DEFAULT 'active',
    analysis_version INT DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_case_contexts_case ON case_contexts(case_id);
CREATE INDEX IF NOT EXISTS idx_case_contexts_user ON case_contexts(user_id);

CREATE TABLE IF NOT EXISTS user_active_cases (
    user_id BIGINT PRIMARY KEY REFERENCES users(user_id) ON DELETE CASCADE,
    case_id BIGINT REFERENCES cases(case_id) ON DELETE CASCADE,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. Test Citizens for Case Intelligence
INSERT INTO users (user_id, username, email, password_hash, full_name, role, is_active, email_verified)
VALUES 
    (201, 'sunita_sharma', 'sunita.sharma@example.com', '$2b$12$K8j7mZ0.z5U/q8M9nO7gbeVvN7gY0a9c1e2f3g4h5i6j7k8l9m0n1', 'Sunita Sharma', 'user', true, true),
    (202, 'user_b', 'user_b@example.com', '$2b$12$K8j7mZ0.z5U/q8M9nO7gbeVvN7gY0a9c1e2f3g4h5i6j7k8l9m0n1', 'User B', 'user', true, true)
ON CONFLICT (user_id) DO UPDATE SET is_active = true, email = EXCLUDED.email;

-- 5. Seeded Lawyers for Zero-Hallucination Matching
INSERT INTO users (user_id, username, email, password_hash, full_name, phone, role, is_active, email_verified)
VALUES
    (101, 'rajesh_deshmukh', 'rajesh.deshmukh@vidhik.ai', '$2b$12$K8j7mZ0.z5U/q8M9nO7gbeVvN7gY0a9c1e2f3g4h5i6j7k8l9m0n1', 'Adv. Rajesh Deshmukh', '+919800000001', 'lawyer', true, true),
    (102, 'vikramaditya_shinde', 'vikramaditya.shinde@vidhik.ai', '$2b$12$K8j7mZ0.z5U/q8M9nO7gbeVvN7gY0a9c1e2f3g4h5i6j7k8l9m0n1', 'Adv. Vikramaditya Shinde', '+919800000002', 'lawyer', true, true),
    (103, 'sunita_rao', 'sunita.rao@vidhik.ai', '$2b$12$K8j7mZ0.z5U/q8M9nO7gbeVvN7gY0a9c1e2f3g4h5i6j7k8l9m0n1', 'Adv. Sunita R. Rao', '+919800000003', 'lawyer', true, true),
    (104, 'pradeep_verma', 'pradeep.verma@vidhik.ai', '$2b$12$K8j7mZ0.z5U/q8M9nO7gbeVvN7gY0a9c1e2f3g4h5i6j7k8l9m0n1', 'Adv. Pradeep K. Verma', '+919800000004', 'lawyer', true, true),
    (105, 'meera_joshi', 'meera.joshi@vidhik.ai', '$2b$12$K8j7mZ0.z5U/q8M9nO7gbeVvN7gY0a9c1e2f3g4h5i6j7k8l9m0n1', 'Adv. Meera N. Joshi', '+919800000005', 'lawyer', true, true),
    (106, 'arvind_shelar', 'arvind.shelar@vidhik.ai', '$2b$12$K8j7mZ0.z5U/q8M9nO7gbeVvN7gY0a9c1e2f3g4h5i6j7k8l9m0n1', 'Adv. Arvind M. Shelar', '+919800000006', 'lawyer', true, true),
    (107, 'rohan_desai', 'rohan.desai@vidhik.ai', '$2b$12$K8j7mZ0.z5U/q8M9nO7gbeVvN7gY0a9c1e2f3g4h5i6j7k8l9m0n1', 'Adv. Rohan K. Desai', '+919800000007', 'lawyer', true, true)
ON CONFLICT (user_id) DO UPDATE SET is_active = true;

INSERT INTO lawyers (lawyer_id, user_id, full_name, email, phone, bar_council_number, specialization, experience_years, court_practice, city, state, office_address, is_verified, is_available)
VALUES
    (1, 101, 'Adv. Rajesh Deshmukh', 'rajesh.deshmukh@vidhik.ai', '+919800000001', 'MAH/4521/2012', 'Constitutional Law, Civil Litigation & Corporate Law', 14, 'High Court of Bombay & City Civil Courts', 'Mumbai', 'Maharashtra', 'Nariman Point, Mumbai', true, true),
    (2, 102, 'Adv. Vikramaditya Shinde', 'vikramaditya.shinde@vidhik.ai', '+919800000002', 'MAH/6721/2015', 'Motor Vehicle Law, MACT Claims & Traffic Enforcement Grievances', 11, 'District & Sessions Court, Pune & MACT', 'Pune', 'Maharashtra', 'Shivajinagar, Pune', true, true),
    (3, 103, 'Adv. Sunita R. Rao', 'sunita.rao@vidhik.ai', '+919800000003', 'MAH/2109/2011', 'Property Law, Tenancy Disputes, Rent Control & Real Estate (RERA)', 15, 'Small Causes Court & MahaRERA Tribunal', 'Mumbai', 'Maharashtra', 'Fort, Mumbai', true, true),
    (4, 104, 'Adv. Pradeep K. Verma', 'pradeep.verma@vidhik.ai', '+919800000004', 'MAH/8912/2013', 'Labour & Employment Law, Wage Recovery & Industrial Disputes', 13, 'Labour Courts & Industrial Court, Mumbai', 'Mumbai', 'Maharashtra', 'Bandra Kurla Complex, Mumbai', true, true),
    (5, 105, 'Adv. Meera N. Joshi', 'meera.joshi@vidhik.ai', '+919800000005', 'MAH/3451/2017', 'Consumer Protection, Banking Grievances & Contract Law', 9, 'District Consumer Forum & Civil Courts, Pune', 'Pune', 'Maharashtra', 'FC Road, Pune', true, true),
    (6, 106, 'Adv. Arvind M. Shelar', 'arvind.shelar@vidhik.ai', '+919800000006', 'MAH/1045/2010', 'Criminal Defense, Bharatiya Nyaya Sanhita (BNS) & Police Procedures (BNSS)', 16, 'Sessions Court & High Court of Bombay', 'Mumbai', 'Maharashtra', 'Kala Ghoda, Mumbai', true, true),
    (7, 107, 'Adv. Rohan K. Desai', 'rohan.desai@vidhik.ai', '+919800000007', 'MAH/5521/2018', 'Cyber Law, Information Technology Act & Digital Evidence (BSA)', 8, 'Cyber Crime Special Court & Civil Court, Pune', 'Pune', 'Maharashtra', 'Kothrud, Pune', true, true)
ON CONFLICT (lawyer_id) DO UPDATE SET 
    full_name = EXCLUDED.full_name,
    specialization = EXCLUDED.specialization,
    city = EXCLUDED.city,
    state = EXCLUDED.state,
    court_practice = EXCLUDED.court_practice,
    experience_years = EXCLUDED.experience_years,
    is_verified = EXCLUDED.is_verified,
    is_available = EXCLUDED.is_available;

-- 6. Lawyer Specializations Seed
INSERT INTO lawyer_specializations (lawyer_id, specialization)
VALUES
    (1, 'Constitutional Law'), (1, 'Civil Litigation'), (1, 'Corporate Law'),
    (2, 'Motor Vehicle Law'), (2, 'MACT Claims'), (2, 'Traffic Enforcement Grievances'),
    (3, 'Property Law'), (3, 'Tenancy Disputes'), (3, 'Rent Control'), (3, 'Real Estate (RERA)'),
    (4, 'Labour & Employment Law'), (4, 'Wage Recovery'), (4, 'Industrial Disputes'),
    (5, 'Consumer Protection'), (5, 'Banking Grievances'), (5, 'Contract Law'),
    (6, 'Criminal Defense'), (6, 'Bharatiya Nyaya Sanhita (BNS)'), (6, 'Police Procedures (BNSS)'),
    (7, 'Cyber Law'), (7, 'Information Technology Act'), (7, 'Digital Evidence (BSA)')
ON CONFLICT (lawyer_id, specialization) DO NOTHING;

-- 7. Lawyer Locations Seed
INSERT INTO lawyer_locations (lawyer_id, city, state, district)
VALUES
    (1, 'Mumbai', 'Maharashtra', 'Mumbai City'),
    (2, 'Pune', 'Maharashtra', 'Pune'),
    (3, 'Mumbai', 'Maharashtra', 'Mumbai City'),
    (4, 'Mumbai', 'Maharashtra', 'Mumbai Suburban'),
    (5, 'Pune', 'Maharashtra', 'Pune'),
    (6, 'Mumbai', 'Maharashtra', 'Mumbai City'),
    (7, 'Pune', 'Maharashtra', 'Pune')
ON CONFLICT DO NOTHING;

COMMIT;
