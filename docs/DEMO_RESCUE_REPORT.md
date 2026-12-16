# VIDHIK AI — Final Demo Rescue Report

Date: 2026-10-30
Branch: `feature/ecourts-case-tracking` (nothing committed, pushed, or deployed)

---

## 1. Root cause of the registration / login failure

Three independent failures, in causal order:

1. **Gmail SMTP from Render is impossible.**
   `OSError: [Errno 101] Network is unreachable` on `smtp.gmail.com:587` means the hosting
   platform cannot open outbound SMTP ports. No application change can fix this; SMTP is not a
   viable delivery channel on Render.

2. **Resend returned HTTP 403 because the sender domain is not verified.**
   The implementation in `email_sms_service.py` was already correct: `POST https://api.resend.com/emails`,
   `Authorization: Bearer $RESEND_API_KEY`, JSON body with `from`/`to`/`subject`/`html`/`text`.
   A 403 from Resend is the documented *sender* rejection:
   `403 validation_error — "The domain.com domain is not verified. Please, add and verify your domain."`
   (Resend API error reference). The configured sender was `SMTP_FROM_EMAIL=no-reply@vidhik.ai`,
   a domain that is not verified on the Resend account — so every send was rejected.
   Until a domain is verified, Resend only permits `from: onboarding@resend.dev`, and in that
   onboarding state it only delivers to the account owner's own address.
   **This is an account-level restriction, not a code defect.**

3. **The signup flow correctly converted that failure into a visible error.**
   `auth_service.register_initiate` deletes the pending OTP and raises HTTP 503
   `"Verification email could not be sent..."` when `send_otp_email(...)` returns `False`.
   That is correct fail-closed behaviour — it was never the bug, it was the messenger.

**Consequence:** no registration OTP could be delivered to an arbitrary examiner/staff address,
so no new account could be created, so there was no way to reach login or 2FA.

Config-level fixes (no code, no rebuild needed) that would restore real delivery:
verify a sending domain in Resend and set `SMTP_FROM_EMAIL` to an address on it, **or** use a
provider that grants a shared sending domain on its free tier (e.g. SendGrid/Mailgun sandboxes
have the same limitation; Brevo offers a verified single-sender option), **or** run the demo
surface described below. Verifying a domain requires DNS control; that is why demo mode exists.

---

## 2. Does the email-delivery fix work?

**Partly — and precisely which part is verified matters.**

| Item | Status |
|---|---|
| Provider selection, credential validation, error classification | **Verified by unit tests** (17 tests) |
| Resend 401 vs 403 vs success handling, safe logging (no keys/OTP) | **Verified by unit tests** |
| `RESEND_FROM_EMAIL` override (lets you use `onboarding@resend.dev` without touching SMTP settings) | **Verified by unit test** |
| Real OTP reaching a real inbox through Resend | **NOT verified — requires your Resend account, a verified domain, and network access.** Not attempted, to avoid using your live API key. |
| Gmail SMTP on Render | **Not fixable** (platform blocks port 587) |

New behaviour in `_dispatch_email`:
- Synthetic/internal recipient domains (`vidhik.ai`, `example.com`, …) are **never** forwarded to a
  real relay outside production. They previously caused NXDOMAIN bounces.
- **Production never simulates delivery.** Previously, in production, a mock-domain recipient
  returned `True` with nothing sent — a silent fake success. Now it fails closed.
- A **partially configured** SMTP setup (e.g. host + user, no password) always fails closed,
  even for synthetic domains, so misconfiguration can't hide behind the mock path.
- `log` / `mock` / `none` providers never report success for a real recipient.
- Resend/SendGrid HTTP failures log the status class (401 = bad key, 403 = sender/domain
  restriction) and never log the key, the header, or the OTP.

---

## 3. Was demo mode implemented?

**Yes** — a deliberately narrow, read-only, synthetic-only surface. It is **disabled by default**.

- `VIDHIK_DEMO_MODE=false` by default (documented in `backend/.env.example`).
- When off, every demo route returns **404** (indistinguishable from "does not exist").
- When on, exposes only hardcoded literal data:
  - `GET /demo` — clearly labelled landing page (`DEMO MODE - SYNTHETIC SAMPLE DATA ONLY`)
  - `GET /api/demo/status` — what is available vs. what needs a real account
  - `GET /api/demo/sample-statutes`
  - `GET /api/demo/sample-assistant`
  - `GET /api/demo/sample-case`
- All demo endpoints are `GET` only (`POST` → 405). No mutation surface exists.
- **No authentication bypass:** demo mode issues no JWT, accepts no token, and does not touch
  `/api/auth/*`. Existing protected routes stay protected (`/api/cases/active` → 401,
  `/api/admin/overview` → 401 were verified live against a running server).
- **No access to private data, structurally:** `app/routers/demo.py` imports no database, auth,
  case, evidence, lawyer, citizen, or admin module — a test asserts this against the module source.
- Nothing was removed from the existing app and no Flutter code was changed.

---

## 4. Files changed

| File | Change |
|---|---|
| `backend/app/services/email_sms_service.py` | Modified — dispatch hardening, production fail-closed, mock-domain handling, Resend/SendGrid error classification, `RESEND_FROM_EMAIL` sender override, safe-mask helpers |
| `backend/app/core/demo_mode.py` | **New** — `is_demo_mode_enabled()` (explicit truthy opt-in only) |
| `backend/app/routers/demo.py` | **New** — read-only synthetic demo router + landing page |
| `backend/app/routers/__init__.py` | Modified — export `demo_router` |
| `backend/app/main.py` | Modified — include `demo_router` |
| `backend/.env.example` | Modified — documented `VIDHIK_DEMO_MODE=false` and `RESEND_FROM_EMAIL` |
| `backend/tests/test_email_provider_routing.py` | **New** — 17 provider/routing tests |
| `backend/tests/test_demo_mode.py` | **New** — 37 demo-mode safety tests |

Not touched: any Flutter/Dart file, any existing test, `Dockerfile`, `.dockerignore`,
`backend/.env`, database migrations.

---

## 5. Actual test results

Backend, full suite (`backend/`, Python 3.14, local PostgreSQL):

```
python -m pytest tests/ -q
384 passed, 1 skipped, 0 failed        exit code 0
```

Two local environment workarounds were required (neither is a product defect):
- `DB_SSLMODE=prefer` — the local PostgreSQL has no TLS but `.env` relies on the default
  `require` used for Neon.
- `TMP` / `TEMP` / `TMPDIR` pointed at a repo-local directory — Windows denied pytest's
  `tmp_path` under `C:\Users\aditi\AppData\Local\Temp\` (`PermissionError: [WinError 5]`).

Breakdown of the security-relevant suites:

| Suite | Result |
|---|---|
| `tests/test_otp_signup_verification.py` | 20 passed — signup+Turnstile, OTP expiry, attempt limits, lockout, single-use, resend cooldown, superseded code, unverified account cannot log in, mock-domain no-bounce, alert recipient |
| `tests/test_production_auth_security.py` | passed — full signup→OTP→2FA→login lifecycle, lockout after 5 attempts, cross-user case isolation |
| `tests/test_email_provider_routing.py` | 17 passed — log/mock/smtp/resend/sendgrid routing, missing keys, 401/403/200/202/405 handling, `RESEND_FROM_EMAIL` |
| `tests/test_demo_mode.py` | 37 passed — off by default, 404 when off, synthetic-only when on, GET-only, no token leakage, admin & case routes still 401, no persistence imports |

Flutter (`vidhik_mobile`, Flutter 3.50.0-1.0.pre / main channel):

```
flutter analyze
0 errors, 1 warning, 59 infos     exit code 1
```
- The single warning is pre-existing and unrelated: unused `_showCaptchaNotice` in
  `lib/screens/auth/auth_screen.dart:61`.
- The 59 infos are mostly `package:flutter/material.dart is deprecated` (this Flutter main-channel
  build deprecates it) plus style lints. No Dart file was modified in this work.

Live HTTP verification against a real `uvicorn` process (not just TestClient):

| Request | `VIDHIK_DEMO_MODE=true` | `VIDHIK_DEMO_MODE=false` |
|---|---|---|
| `GET /demo` | 200, banner present | 404 |
| `GET /api/demo/status` | 200 | 404 |
| `GET /api/cases/active` | 401 | 401 |
| `GET /api/admin/overview` | 401 | 401 |
| `GET /api/health` | 200 | 200 |

**Not run / not verifiable here:**

| Check | Status |
|---|---|
| Resend live OTP delivery | **Requires a live external service** (your Resend account + verified domain). Not attempted. |
| Gmail SMTP from Render | **Not fixable / not run** (platform blocks the port) |
| `docker build` | **Run and passed** — `docker build -t vidhik-backend:localcheck .` succeeded (Docker 29.6.1) |
| App import + demo routes **inside the built image** (Python 3.11.17, the Render runtime) | **Verified** — `/demo` 200 with banner, `/api/demo/*` 200, `POST` 405; with `APP_ENV=production VIDHIK_DEMO_MODE=false` all demo routes **404** |
| Flutter widget/device tests | **Not run** — no Dart change; `flutter analyze` only |
| Any deployment | **Not done** — awaiting your explicit approval |

---

## 6. Remaining blockers

1. **Real OTP delivery to a third-party email address** is still impossible without a verified
   Resend domain (or an equivalent provider with a verified sender). Demo mode works around it
   for examination purposes but does **not** create accounts.
2. **Registration on the deployed service will keep returning 503** until email delivery is
   genuinely available. That response is correct and intentional.
3. **Login still requires 2FA (TOTP).** Even with working email, an examiner needs an
   authenticator app (Google Authenticator / Authy) and the recovery codes. Verify you have a
   working account + authenticator before the exam, via the steps in §7.
4. **The admin account is unverified.** `require_admin` exists in code; I could not confirm a
   usable admin row exists in the Neon database, and I did not create one.
5. **Deployed image is stale.** Local changes take effect only after you build/push a new image
   and point Render at it (§8), because Render runs the Docker Hub image.
6. Pre-existing follow-ups (untouched, out of scope): 1 Flutter analyzer warning, and untracked
   `database/migrations/*.sql` files that are not in Git.

---

## 7. Exact local testing commands (Windows `cmd.exe`)

```bat
cd C:\Users\aditi\Desktop\Capstone\Vidhik\backend

REM full backend suite (local Postgres without TLS + workspace temp dir)
set DB_SSLMODE=prefer
set TMP=%CD%\.pytest_temp
set TEMP=%CD%\.pytest_temp
mkdir .pytest_temp 2>nul
python -m pytest tests/ -q

REM only the security-critical suites
python -m pytest tests/test_otp_signup_verification.py tests/test_production_auth_security.py tests/test_email_provider_routing.py tests/test_demo_mode.py -q

REM run the API and inspect the demo surface
set VIDHIK_DEMO_MODE=true
python -m uvicorn app.main:app --host 127.0.0.1 --port 8099
REM then open http://127.0.0.1:8099/demo
```

Manual login check with a real account (do this before the exam):

```bat
curl -s -X POST http://127.0.0.1:8099/api/auth/login -H "Content-Type: application/json" ^
  -d "{\"identifier\":\"YOUR_EMAIL\",\"password\":\"YOUR_PASSWORD\",\"turnstile_token\":\"1x0000000000000000000000000000000AA\"}"
```
A 200 with `"status":"2fa_required"` proves credentials + 2FA challenge work. Then submit the
6-digit authenticator code to `POST /api/auth/2fa/verify-login`.

Flutter:

```bat
cd C:\Users\aditi\Desktop\Capstone\Vidhik\vidhik_mobile
flutter analyze
flutter run
```

---

## 8. Docker build and tag (Windows `cmd.exe`) — only if you approve a deploy

```bat
cd C:\Users\aditi\Desktop\Capstone\Vidhik
docker build -t YOUR_DOCKERHUB_USER/vidhik-backend:demo-2026-10-30 .
docker login
docker push YOUR_DOCKERHUB_USER/vidhik-backend:demo-2026-10-30
```

The existing `Dockerfile` is unchanged and already correct for Render: `python:3.11-slim`,
`pip install -r backend/requirements.txt`, `COPY backend /app/backend`, and
`uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-10000}`. `.dockerignore` excludes `.env`,
so no secrets are baked into the image. This build was executed successfully as
`vidhik-backend:localcheck`, and the new demo routes were exercised inside that image under
Python 3.11.17 (both `VIDHIK_DEMO_MODE=true` and `false`).

---

## 9. Separate demo environment on Render

1. Render → **New** → **Web Service** → **Deploy an existing image** →
   `docker.io/YOUR_DOCKERHUB_USER/vidhik-backend:demo-2026-10-30`.
2. Environment variables for the demo service:

   | Key | Value |
   |---|---|
   | `APP_ENV` | `production` |
   | `VIDHIK_DEMO_MODE` | `true` |
   | `DATABASE_URL` | the same Neon URL (read-only use by other modules; demo endpoints never touch it) |
   | `JWT_SECRET_KEY` | 64-char hex secret, different from the main service |
   | `SESSION_SECRET` | different 64-char hex secret |
   | `ALLOWED_ORIGINS` | the demo service URL |
   | `EMAIL_PROVIDER` | `log` |
   | `TURNSTILE_SITE_KEY` / `TURNSTILE_SECRET_KEY` | real Cloudflare keys, or leave unset |

   Do **not** set `SMTP_*` credentials on the demo service — with the new dispatch logic a
   synthetic domain plus configured credentials would attempt a real relay outside production
   only, and production never simulates.
3. Deploy, then open `https://<demo-service>/demo`. It must show the orange
   `DEMO MODE - SYNTHETIC SAMPLE DATA ONLY` banner.
4. Confirm `https://<demo-service>/api/admin/overview` and `/api/cases/active` return 401.

Leave the **existing production service untouched** unless you explicitly decide otherwise.

---

## 10. Rollback

Nothing was committed, pushed, or deployed, so Git rollback is not required. If you deploy:

1. **Fastest:** Render → service → **Deploys** → previous deploy → **Rollback**.
2. **Demo flag off (no rebuild):** set `VIDHIK_DEMO_MODE=false` on the demo service and restart.
   Demo routes return 404; the rest of the app is unaffected.
3. **Code revert:** `git checkout -- backend/app/services/email_sms_service.py` and delete
   `backend/app/core/demo_mode.py`, `backend/app/routers/demo.py`, `backend/tests/test_demo_mode.py`,
   then revert the two-line registration in `routers/__init__.py` and `main.py`.
4. **No database rollback is needed** — no migration was added or altered by this work.

---

## 11. Verified vs. still manual

**Verified by executed commands:**

- 384 backend tests pass (exit 0), including every auth/OTP/2FA/lockout/authorization test listed above.
- Email dispatch fails closed in production for synthetic domains; partial SMTP config fails closed;
  Resend 401/403/200, SendGrid 202/403, and `RESEND_FROM_EMAIL` behave as specified.
- Demo mode is off by default, 404 when off, synthetic-only and read-only when on, and issues no token.
- Real uvicorn process: `/demo` 200 with flag on and 404 with flag off; `/api/cases/active` and
  `/api/admin/overview` still 401 in both modes.
- `docker build` of the repository Dockerfile succeeds, and inside that image (Python 3.11.17)
  the app imports, `/demo` renders with the banner, `POST` to a demo route returns 405, and with
  `APP_ENV=production VIDHIK_DEMO_MODE=false` every demo route returns 404.
- `flutter analyze`: 0 errors.

**Still requires manual testing / your action:**

- A real OTP arriving in a real inbox (needs a verified Resend domain).
- A real end-to-end signup + authenticator enrolment on the deployed instance.
- Confirming a usable admin account exists in Neon.
- Pushing the image and deploying on Render (not performed — needs your approval).
