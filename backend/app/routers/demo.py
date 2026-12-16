"""
Vidhik Platform - Read-Only Demonstration Surface
================================================
Exposes a clearly labelled, explicitly opt-in demo experience for examiners who
cannot complete email-OTP registration on the deployed instance.

Hard security boundary
----------------------
This module deliberately imports **no** database layer, no auth service, and no
user/evidence/case service. Every payload below is a literal, synthetic record
written in this file. There is therefore no code path from a demo request to a
real user record, FIR, evidence file, or administrative operation.

Existing application routes keep their normal authentication: demo mode never
issues a JWT, never marks a request as authenticated, and never changes the
behaviour of ``/api/auth/*`` or any protected router.
"""

from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.responses import HTMLResponse

from app.core.demo_mode import is_demo_mode_enabled

DEMO_BANNER = "DEMO MODE - SYNTHETIC SAMPLE DATA ONLY"

SYNTHETIC_STATUTES = [
    {
        "synthetic": True,
        "act": "Bharatiya Nyaya Sanhita, 2023",
        "section": "303",
        "title": "Theft",
        "plain_language_summary": (
            "Illustrative demo text: dishonest taking of movable property without consent, "
            "described in ordinary language. Sample data, not legal advice."
        ),
    },
    {
        "synthetic": True,
        "act": "Bharatiya Nyaya Sanhita, 2023",
        "section": "115",
        "title": "Voluntarily causing hurt",
        "plain_language_summary": (
            "Illustrative demo text: intentionally causing bodily pain or injury. "
            "Sample data, not legal advice."
        ),
    },
    {
        "synthetic": True,
        "act": "Bharatiya Nagarik Suraksha Sanhita, 2023",
        "section": "173",
        "title": "Information in cognizable cases (FIR)",
        "plain_language_summary": (
            "Illustrative demo text describing how a cognizable offence is reported to police "
            "and recorded. Sample data, not legal advice."
        ),
    },
]

SYNTHETIC_ASSISTANT_TURN = {
    "synthetic": True,
    "question": "My landlord refuses to return my security deposit after I vacated the flat. What can I do?",
    "answer": (
        "Demo answer: this is a synthetic assistant response for presentation purposes. "
        "A real answer would cite retrieved statutory provisions and the recorded retrieval "
        "sources. Typical guidance involves a written demand notice, then a civil suit for "
        "recovery of the deposit. This is demonstration content, not legal advice."
    ),
    "citations": [
        {"synthetic": True, "act": "Transfer of Property Act, 1882", "section": "108", "note": "Synthetic citation record"},
        {"synthetic": True, "act": "Indian Contract Act, 1872", "section": "74", "note": "Synthetic citation record"},
    ],
}

SYNTHETIC_CASE = {
    "synthetic": True,
    "case_id": "DEMO-CASE-0001",
    "client_name": "Demo Client (fictional)",
    "matter_type": "Tenancy deposit dispute",
    "court": "Demo District Court",
    "cnr_number": "DEMO000000000001",
    "status": "demo_only",
    "timeline": [
        {"date": "2026-01-10", "event": "Tenancy agreement signed (synthetic record)"},
        {"date": "2026-08-01", "event": "Flat vacated, deposit requested (synthetic record)"},
        {"date": "2026-08-20", "event": "Written demand notice issued (synthetic record)"},
    ],
    "next_actions": [
        "Draft a demand notice (feature available after real sign-in)",
        "Compile payment evidence (feature available after real sign-in)",
    ],
}


def _require_demo_mode() -> None:
    """Fail closed: when demo mode is off the routes behave as if they do not exist."""
    if not is_demo_mode_enabled():
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Not Found")


router = APIRouter(dependencies=[Depends(_require_demo_mode)])


@router.get("/api/demo/status", tags=["Demo Mode"], summary="Demo Mode Status")
def demo_status():
    """Describes exactly what the demo exposes and what still requires authentication."""
    return {
        "demo_mode": True,
        "synthetic_data_only": True,
        "banner": DEMO_BANNER,
        "disclaimer": "Synthetic data for evaluation only. Not legal advice.",
        "available_without_account": [
            "Sample statutory summaries",
            "Sample AI assistant answer with synthetic citations",
            "Sample case-tracking record",
            "Read-only tour of the platform",
        ],
        "requires_real_authentication": [
            "Registration and email OTP verification",
            "Login and two-factor authentication",
            "Saving cases, documents, or complaints",
            "Evidence upload and analysis",
            "Lawyer workspace, account and administration features",
        ],
    }


@router.get("/api/demo/sample-statutes", tags=["Demo Mode"], summary="Synthetic Statute Samples")
def demo_sample_statutes():
    return {"demo_mode": True, "synthetic_data_only": True, "stats": SYNTHETIC_STATUTES}


@router.get("/api/demo/sample-assistant", tags=["Demo Mode"], summary="Synthetic Assistant Sample")
def demo_sample_assistant():
    return {"demo_mode": True, "synthetic_data_only": True, "turn": SYNTHETIC_ASSISTANT_TURN}


@router.get("/api/demo/sample-case", tags=["Demo Mode"], summary="Synthetic Case Sample")
def demo_sample_case():
    return {"demo_mode": True, "synthetic_data_only": True, "case": SYNTHETIC_CASE}


@router.get("/demo", response_class=HTMLResponse, tags=["Demo Mode"], summary="Demo Landing Page")
def demo_landing_page():
    """A self-contained landing page so an examiner can open the demo without email OTP."""
    statute_rows = "".join(
        f"<tr><td>{s['act']}</td><td>{s['section']}</td><td>{s['title']}</td></tr>"
        for s in SYNTHETIC_STATUTES
    )
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>VIDHIK AI - Demo Mode</title>
<style>
  body {{ font-family: -apple-system, Segoe UI, Roboto, Arial, sans-serif; background:#0b1120; color:#e2e8f0; margin:0; padding:32px; }}
  .wrap {{ max-width: 900px; margin: 0 auto; }}
  .banner {{ background:#7c2d12; border:1px solid #f97316; color:#fed7aa; padding:12px 16px; border-radius:8px; font-weight:700; letter-spacing:.5px; }}
  h1 {{ font-size:26px; margin:20px 0 4px; }}
  h2 {{ font-size:18px; margin-top:28px; color:#93c5fd; }}
  p, li {{ line-height:1.6; color:#cbd5e1; }}
  table {{ width:100%; border-collapse:collapse; margin-top:8px; font-size:14px; }}
  th, td {{ text-align:left; padding:8px; border-bottom:1px solid #334155; }}
  th {{ color:#93c5fd; }}
  code {{ background:#1e293b; padding:2px 6px; border-radius:4px; color:#7dd3fc; }}
</style>
</head>
<body>
<div class="wrap">
  <div class="banner">{DEMO_BANNER}</div>
  <h1>VIDHIK AI - Demonstration Mode</h1>
  <p>This instance runs in an explicitly enabled demo mode so the platform can be evaluated without
  completing email-OTP registration. Everything below is hardcoded synthetic sample data.</p>

  <h2>Sample statute summaries</h2>
  <table>
    <tr><th>Act</th><th>Section</th><th>Title</th></tr>
    {statute_rows}
  </table>

  <h2>Sample assistant answer</h2>
  <p><strong>Question:</strong> {SYNTHETIC_ASSISTANT_TURN['question']}</p>
  <p><strong>Answer:</strong> {SYNTHETIC_ASSISTANT_TURN['answer']}</p>

  <h2>Sample case record</h2>
  <p><code>{SYNTHETIC_CASE['case_id']}</code> - {SYNTHETIC_CASE['matter_type']} -
  {SYNTHETIC_CASE['status']}</p>

  <h2>Requires a real account</h2>
  <ul>
    <li>Registration, email verification and login (including two-factor authentication)</li>
    <li>Saving cases, documents, complaints and evidence</li>
    <li>Lawyer workspace, account settings and administration</li>
  </ul>

  <h2>Demo JSON endpoints</h2>
  <ul>
    <li><code>GET /api/demo/status</code></li>
    <li><code>GET /api/demo/sample-statutes</code></li>
    <li><code>GET /api/demo/sample-assistant</code></li>
    <li><code>GET /api/demo/sample-case</code></li>
  </ul>
  <p>All demo endpoints are read-only and backed only by synthetic data. Real authentication is
  unchanged and demo mode never issues a session token.</p>
</div>
</body>
</html>"""
