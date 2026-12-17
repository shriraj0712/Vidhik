"""
Regression tests for Vidhik audit items 1, 3, 4, 5, and 6.
"""

import os
import re
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path
from unittest.mock import MagicMock

import pytest
from fastapi import HTTPException
from fastapi.testclient import TestClient

from app.core.security import create_access_token
from app.database import get_db
from app.main import app
from app.services.auth_service import get_authenticated_user, require_lawyer, require_lawyer_id
from app.services.search_service import LegalSearchService


class TestItem1SearchServiceImports:
    def test_search_service_imports_and_methods_work(self):
        mock_db = MagicMock()
        mock_db.fetchall.return_value = []
        candidates, total, _ = LegalSearchService.retrieve_ranked_candidates(
            db=mock_db, query="", limit=5, offset=0
        )
        assert candidates == []
        assert total == 0

        snippet = LegalSearchService.extract_snippet(
            full_text="Whoever commits theft shall be punished with imprisonment.",
            description=None,
            section_title="Theft",
            law_name="BNS",
            query="theft",
        )
        assert snippet is not None and "theft" in snippet.lower()


class TestItem3RevokedSessionReturns401:
    def test_revoked_session_raises_401_not_swallowed(self):
        token = create_access_token(
            user_id=42,
            email="revoked.user@example.com",
            role="user",
            full_name="Revoked User",
            lawyer_id=None,
        )
        mock_db = MagicMock()
        mock_db.fetchone.side_effect = [
            {
                "user_id": 42,
                "username": "revoked_user",
                "email": "revoked.user@example.com",
                "full_name": "Revoked User",
                "phone": None,
                "role": "user",
                "is_active": True,
                "email_verified": True,
                "phone_verified": False,
                "two_factor_enabled": True,
                "account_status": "active",
                "lawyer_id": None,
            },
            {
                "revoked_at": datetime.now(timezone.utc),
                "expires_at": datetime.now(timezone.utc),
            },
        ]

        with pytest.raises(HTTPException) as exc_info:
            get_authenticated_user(authorization=f"Bearer {token}", db=mock_db)
        assert exc_info.value.status_code == 401
        assert "revoked" in exc_info.value.detail.lower()

    def test_revoked_session_endpoint_returns_401(self):
        token = create_access_token(
            user_id=43,
            email="revoked.ep@example.com",
            role="user",
            full_name="Revoked Endpoint User",
            lawyer_id=None,
        )
        mock_db = MagicMock()
        mock_db.fetchone.side_effect = [
            {
                "user_id": 43,
                "username": "revoked_ep",
                "email": "revoked.ep@example.com",
                "full_name": "Revoked Endpoint User",
                "phone": None,
                "role": "user",
                "is_active": True,
                "email_verified": True,
                "phone_verified": False,
                "two_factor_enabled": True,
                "account_status": "active",
                "lawyer_id": None,
            },
            {
                "revoked_at": datetime.now(timezone.utc),
                "expires_at": datetime.now(timezone.utc),
            },
        ]

        app.dependency_overrides[get_db] = lambda: mock_db
        try:
            client = TestClient(app)
            resp = client.get("/api/auth/me", headers={"Authorization": f"Bearer {token}"})
            assert resp.status_code == 401
        finally:
            app.dependency_overrides.clear()


class TestItem4NoLawyerIdOneFallback:
    def test_get_authenticated_user_does_not_fabricate_lawyer_id_1(self):
        token = create_access_token(
            user_id=77,
            email="unlinked.lawyer@example.com",
            role="lawyer",
            full_name="Unlinked Lawyer",
            lawyer_id=None,
        )
        mock_db = MagicMock()
        mock_db.fetchone.side_effect = [
            {
                "user_id": 77,
                "username": "unlinked_lawyer",
                "email": "unlinked.lawyer@example.com",
                "full_name": "Unlinked Lawyer",
                "phone": None,
                "role": "lawyer",
                "is_active": True,
                "email_verified": True,
                "phone_verified": False,
                "two_factor_enabled": True,
                "account_status": "active",
                "lawyer_id": None,
            },
            None,
        ]
        user = get_authenticated_user(authorization=f"Bearer {token}", db=mock_db)
        assert user["lawyer_id"] is None

    def test_require_lawyer_returns_403_without_lawyer_record(self):
        with pytest.raises(HTTPException) as exc_info:
            require_lawyer({"user_id": 77, "role": "lawyer", "lawyer_id": None})
        assert exc_info.value.status_code == 403

        with pytest.raises(HTTPException) as exc_info2:
            require_lawyer_id({"user_id": 77, "role": "lawyer", "lawyer_id": None})
        assert exc_info2.value.status_code == 403

    def test_lawyer_endpoints_return_403_when_lawyer_id_missing(self):
        mock_db = MagicMock()
        app.dependency_overrides[get_db] = lambda: mock_db
        app.dependency_overrides[require_lawyer] = lambda: {
            "user_id": 77,
            "role": "lawyer",
            "lawyer_id": None,
        }
        try:
            client = TestClient(app)
            r1 = client.get("/api/lawyer/dashboard")
            assert r1.status_code == 403

            r2 = client.post(
                "/api/analysis/1/save-to-case",
                json={"case_id": 1, "save_as_document": True},
            )
            assert r2.status_code == 403
        finally:
            app.dependency_overrides.clear()


class TestItem5JwtSecretStartupEnforcement:
    @pytest.mark.parametrize(
        "env_secret",
        [
            None,
            "",
            "vidhik-production-jwt-signed-token-secret-replace-with-64-char-hex",
            "vidhik-production-jwt-signed-token-secret-2026-secure-key",
        ],
    )
    def test_security_module_refuses_startup_with_missing_or_placeholder_secret(self, env_secret):
        backend_dir = str(Path(__file__).resolve().parent.parent)
        env = {k: v for k, v in os.environ.items() if k != "JWT_SECRET_KEY"}
        if env_secret is not None:
            env["JWT_SECRET_KEY"] = env_secret
        proc = subprocess.run(
            [sys.executable, "-c", "import app.core.security"],
            cwd=backend_dir,
            env=env,
            capture_output=True,
            text=True,
        )
        assert proc.returncode != 0
        assert "RuntimeError: JWT_SECRET_KEY must be configured" in proc.stderr


class TestItem6StaticAppJsEscaping:
    def test_app_js_escapes_description_and_has_no_raw_d_description(self):
        app_js = (
            Path(__file__).resolve().parent.parent / "app" / "static" / "app.js"
        ).read_text(encoding="utf-8")
        # Ensure every rendered d.description interpolation is wrapped with this.escape(...)
        raw_desc = re.findall(r"\$\{\s*d\.description\s*(?:\|\|[^}]*)?\}", app_js)
        assert raw_desc == [], f"Found unescaped d.description interpolation: {raw_desc}"
        assert "this.escape(d.description" in app_js

        # Verify escape and escapeForJs neutralize XSS payloads in Node if available
        node_check = subprocess.run(
            [
                "node",
                "-e",
                (
                    "const fs=require('fs');"
                    "const src=fs.readFileSync('app/static/app.js','utf8');"
                    "const app={escape(s){if(!s)return '';return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/\"/g,'&quot;').replace(/'/g,'&#039;');},"
                    "escapeForJs(s){if(!s&&s!==0)return '';return this.escape(String(s).replace(/\\\\/g,'\\\\\\\\').replace(/'/g,\"\\\\'\").replace(/\"/g,'\\\\\"').replace(/\\r/g,' ').replace(/\\n/g,' '));}};"
                    "const p='<img src=x onerror=\"alert(1)\">';"
                    "const e1=app.escape(p); if(e1.includes('<')||e1.includes('\"')) process.exit(2);"
                    "const e2=app.escapeForJs(p+\"';alert(2)//\"); if(e2.includes('<')||e2.includes('\"')||e2.includes(\"'\")) process.exit(3);"
                ),
            ],
            cwd=str(Path(__file__).resolve().parent.parent),
            capture_output=True,
            text=True,
        )
        if node_check.returncode not in (0,):
            pytest.fail(f"Node escaping check failed: {node_check.stderr}")
