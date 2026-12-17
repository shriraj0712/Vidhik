# VIDHIK AI — Indian Legal Intelligence & Case Workspace

**VIDHIK AI** is a FastAPI + PostgreSQL + vanilla JS legal intelligence and workflow platform for Indian statutory law, integrating hardened authentication (email OTP, Turnstile CAPTCHA, mandatory RFC 6238 2FA, session revocation), citizen and advocate workspaces, statutory search, grounded RAG/AI assistance, document/video analysis, and a 24 Bare Acts knowledge base.

---

## Architecture Overview

```text
Vidhik/
├── backend/
│   ├── app/
│   │   ├── core/            # Security (bcrypt, JWT, TOTP 2FA, Turnstile, OAuth) & demo_mode flag
│   │   ├── middleware/      # Security headers & sliding-window rate limiter
│   │   ├── routers/         # 30 registered FastAPI routers (172 routes)
│   │   ├── schemas/         # Pydantic request/response models
│   │   ├── services/        # Auth, citizen, lawyer, case intelligence, search, RAG, AI, evidence
│   │   ├── static/          # Vanilla JS SPA (index.html, app.js, i18n.js, styles.css)
│   │   ├── database.py      # Threaded psycopg2 pool & startup migration 011
│   │   └── main.py          # FastAPI entrypoint & static SPA routes
│   ├── tests/               # Pytest automated suite
│   ├── requirements.txt
│   └── .env.example
├── data/
│   ├── knowledge_base/      # 24 Bare Acts JSONs (acts/), BNS/BNSS/BSA, predecessor mappings
│   └── Legal_Dataset/       # Source PDFs & extracted text
├── database/
│   ├── schema.sql           # Authoritative PostgreSQL schema dump (73 tables)
│   └── migrations/          # Incremental SQL migrations (001, 002, 006, 007, 009, 010, 011, 012, 013)
├── vidhik_mobile/           # Flutter mobile client
└── scripts/                 # Dataset compilation & verification scripts
```

---

## Implemented & Verified Capabilities

| Capability | Current Status | Implementation Notes |
| :--- | :--- | :--- |
| **Authentication & Security** | ✅ **Operational** | Email OTP signup verification (`/api/auth/register-initiate`, `/api/auth/verify-otp`), mandatory TOTP 2FA (`/api/auth/2fa/setup-verify`, `/api/auth/2fa/verify-login`), 8 one-time recovery codes, Google OAuth, Cloudflare Turnstile check, bcrypt cost-12 hashing, account lockout (5 attempts), session revocation (`login_sessions` checked on every request; revoked tokens return HTTP `401`), and RBAC (`require_citizen`, `require_lawyer` requiring an active `lawyers` record or returning `403`, `require_admin`). |
| **JWT Configuration** | ✅ **Fail-Closed** | `JWT_SECRET_KEY` is mandatory in all environments; startup fails with `RuntimeError` if missing or left at a placeholder value. |
| **Citizen Workspace** | ✅ **Operational** | Dashboard, case tracking, document vault, hearings, bookmarks, search history, notifications, and 25 procedural guides (`/api/citizen/*`, `/api/documentation/*`). |
| **Lawyer Workspace** | ✅ **Operational** | Advocate dashboard, client roster, case briefs, documents, hearings, confidential notes, eCourts CNR court-reference tracking, and public lawyer directory (`/api/lawyer/*`). *Note: `case_notes.is_pinned` is queried by `LawyerService` and `DocumentAnalysisService`, while `database/schema.sql` currently defines `case_notes.is_confidential` without `is_pinned`.* |
| **Case Intelligence** | ✅ **Operational** | Situation analysis, ranked statutory provisions, action plans, document checklists, procedure pathways, emotional indicator triage, and database-driven lawyer matching (`/api/cases/*`). |
| **Legal Search & Knowledge** | ✅ **Operational** | Multi-field statutory search (`/api/search`), `/api/laws/*`, `/api/sections/*`, `/api/knowledge/*` (24 Bare Acts, BNS/BNSS/BSA offences, punishments, SC judgments, predecessor mappings). |
| **AI Assistant, RAG & Drafting** | ✅ **Operational** | Multi-turn legal chat (`/api/assistant/chat`), grounded RAG (`/api/rag/*`), complaint/FIR generator (`/api/v1/complaint-generator/*`), resolution decision engine (`/api/resolution/*`), authority recommender (`/api/authorities/*`, `/api/authority/*`), with `mock` / `gemini` / `openai` / `ollama` providers. |
| **Document & Video Evidence** | ✅ **Operational** | PDF/DOCX clause & risk analysis (`/api/analysis/*`) and video evidence upload, transcript, visual observation, and `.docx` reporting (`/api/evidence/*`). |
| **Constitutional, Traffic & Voice** | ✅ **Operational** | Constitutional rights (`/api/constitutional/*`), traffic fine tools (`/api/traffic/*`), voice endpoints (`/api/voice/*`), and English/Hindi/Marathi SPA localization (`i18n.js`). |
| **Admin Console** | ✅ **Operational** | Audit log inspection and user account management (`/api/admin/*`, restricted to `admin` role). |
| **Opt-in Demo Mode** | ✅ **Disabled by Default** | Read-only synthetic sample endpoints (`/demo`, `/api/demo/*`) return `404` unless `VIDHIK_DEMO_MODE=true`. Never issues tokens or accesses database records. |

---

## 24 Indian Bare Acts Knowledge Base

`data/knowledge_base/acts/` contains 24 JSON files (`act_01_bns.json` through `act_24_ibc.json`, 3,266 entries total):

- `act_01_bns.json` (362), `act_02_bnss.json` (164), `act_03_bsa.json` (168), `act_04_it_act.json` (217), `act_05_pocso_act.json` (45), `act_06_jj_act.json` (110), `act_07_pwdva.json` (37), `act_08_dpa.json` (6), `act_09_posh_act.json` (29), `act_10_hma.json` (33), `act_11_hsa.json` (35), `act_12_sma.json` (50), `act_13_ica.json` (279), `act_14_sra.json` (43), `act_15_tpa.json` (136), `act_16_registration_act.json` (111), `act_17_ni_act.json` (149), `act_18_cpa.json` (107), `act_19_mva.json` (224), `act_20_rti_act.json` (31), `act_21_lsaa.json` (33), `act_22_arbitration_act.json` (98), `act_23_companies_act.json` (495), `act_24_ibc.json` (304).

**Known Data Quality Limitations (Under Audit):**
- Several source PDFs in `data/Legal_Dataset/PDFs/` (`IT Act`, `IBC`, `MVA`, `CPA`, `BNSS`) are Hindi/legacy-font/OCR-garbled PDFs, resulting in non-English or malformed section text in those JSONs.
- Parser boundary matching also created duplicate section numbers (e.g., footnotes, Arrangement-of-Sections TOC entries, and Schedule items) and `< 60`-character repealed/footnote entries in acts such as `ICA`, `TPA`, `IT Act`, `IBC`, and `BNS`.

---

## Database Setup (PostgreSQL)

1. **Prerequisites**: Python 3.10+ (tested on Python 3.14) and PostgreSQL 14+ (tested on PostgreSQL 18).
2. **Initialize an empty database from the authoritative schema** ([database/schema.sql](database/schema.sql), 73 tables):
   ```bash
   createdb -U postgres vidhik_db
   psql -U postgres -d vidhik_db -v ON_ERROR_STOP=1 -f database/schema.sql
   ```
   > Note: Running `database/migrations/*.sql` sequentially on a blank database does not complete cleanly on its own because `006`/`007`/`010` reference `users` (created in `011`), `009_case_intelligence_and_context.sql` alters `lawyers` (not created in `001`–`013`), and 29 tables exist only in `database/schema.sql`. Use `database/schema.sql` as the baseline schema.

---

## Installation & Running Locally

1. **Configure environment (`backend/.env`):**
   ```bash
   cd backend
   cp .env.example .env
   ```
   Set a real random `JWT_SECRET_KEY` (the `.env.example` placeholder is rejected on startup), PostgreSQL credentials (`DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` or `DATABASE_URL`), `DB_SSLMODE=prefer` for local non-TLS PostgreSQL, and `LLM_PROVIDER=mock` (or `gemini`/`openai`/`ollama`).
2. **Install dependencies and run:**
   ```bash
   pip install -r requirements.txt
   uvicorn app.main:app --host 127.0.0.1 --port 8000
   ```
3. **Endpoints & UI:**
   - Web SPA: `http://127.0.0.1:8000/` (`/citizen`, `/lawyer`)
   - OpenAPI Docs: `http://127.0.0.1:8000/docs`
   - Health: `http://127.0.0.1:8000/health` (and `/health/ready`)

---

## Testing

From `backend/`:
```bash
# Local non-TLS PostgreSQL
set DB_SSLMODE=prefer
python -m pytest tests/ -q
```
- `backend/tests/conftest.py` supplies a test-only `JWT_SECRET_KEY` when none is set in the environment.
- `tests/test_ollama_provider.py` skips 1 live-Ollama test when no local Ollama server is running on port `11434`.
- `tests/test_case_intelligence.py` expects seeded database rows (`lawyers` IDs 2–4 and test user `201`) present in the populated `vidhik_db` database.

---

## Responsible Use & Legal Disclaimer

VIDHIK AI provides automated legal information and workflow assistance only. It does **not** provide formal legal advice or substitute for qualified legal counsel. Always verify statutory text against official Government Gazettes and competent authorities.
