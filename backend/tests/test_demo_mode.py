"""
Demo Mode Safety Tests
======================
Proves the read-only demonstration surface:
- is disabled by default (routes behave as if they do not exist),
- exposes only synthetic data,
- cannot be reached when the flag is off,
- never issues or accepts a session token,
- leaves all existing authenticated/admin routes protected.
"""

import os
from pathlib import Path
from unittest.mock import patch

import pytest
from fastapi.testclient import TestClient

from app.core.demo_mode import is_demo_mode_enabled
from app.main import app

DEMO_PATHS = (
    "/api/demo/status",
    "/api/demo/sample-statutes",
    "/api/demo/sample-assistant",
    "/api/demo/sample-case",
    "/demo",
)


@pytest.fixture()
def client():
    return TestClient(app)


@pytest.fixture()
def demo_enabled():
    with patch.dict(os.environ, {"VIDHIK_DEMO_MODE": "true"}):
        yield


@pytest.fixture()
def demo_disabled():
    with patch.dict(os.environ, {"VIDHIK_DEMO_MODE": "false"}):
        yield


class TestDemoModeConfiguration:
    def test_demo_mode_is_disabled_by_default(self):
        env_without_flag = {k: v for k, v in os.environ.items() if k != "VIDHIK_DEMO_MODE"}
        with patch.dict(os.environ, env_without_flag, clear=True):
            assert is_demo_mode_enabled() is False

    @pytest.mark.parametrize("value", ["false", "0", "no", "off", "", "garbage", "TRUE-ish"])
    def test_demo_mode_requires_explicit_truthy_flag(self, value):
        with patch.dict(os.environ, {"VIDHIK_DEMO_MODE": value}):
            assert is_demo_mode_enabled() is False

    @pytest.mark.parametrize("value", ["true", "TRUE", "1", "yes", "on"])
    def test_demo_mode_accepts_explicit_truthy_values(self, value):
        with patch.dict(os.environ, {"VIDHIK_DEMO_MODE": value}):
            assert is_demo_mode_enabled() is True


class TestDemoModeDisabledBehaviour:
    @pytest.mark.usefixtures("demo_disabled")
    @pytest.mark.parametrize("path", DEMO_PATHS)
    def test_demo_routes_are_absent_when_disabled(self, client, path):
        assert client.get(path).status_code == 404


class TestDemoModeEnabledBehaviour:
    @pytest.mark.usefixtures("demo_enabled")
    @pytest.mark.parametrize("path", ("/api/demo/status", "/api/demo/sample-statutes",
                                      "/api/demo/sample-assistant", "/api/demo/sample-case", "/demo"))
    def test_demo_routes_available_when_enabled(self, client, path):
        resp = client.get(path)
        assert resp.status_code == 200
        assert "DEMO" in resp.text.upper()

    @pytest.mark.usefixtures("demo_enabled")
    def test_demo_status_declares_synthetic_only(self, client):
        body = client.get("/api/demo/status").json()
        assert body["demo_mode"] is True
        assert body["synthetic_data_only"] is True
        # Unauthenticated capabilities must not include account or admin operations.
        joined = " ".join(body["requires_real_authentication"]).lower()
        for keyword in ("registration", "two-factor", "evidence", "administration"):
            assert keyword in joined

    @pytest.mark.usefixtures("demo_enabled")
    @pytest.mark.parametrize("path", ("/api/demo/sample-statutes", "/api/demo/sample-assistant", "/api/demo/sample-case"))
    def test_demo_payloads_are_flagged_synthetic(self, client, path):
        body = client.get(path).json()
        assert body["synthetic_data_only"] is True
        assert "synthetic" in str(body).lower()

    @pytest.mark.usefixtures("demo_enabled")
    @pytest.mark.parametrize("path", DEMO_PATHS)
    def test_demo_routes_are_read_only(self, client, path):
        # Demo routes provide no mutation surface at all.
        assert client.post(path).status_code == 405

    @pytest.mark.usefixtures("demo_enabled")
    def test_demo_mode_never_issues_a_token(self, client):
        for path in DEMO_PATHS:
            body = client.get(path).text.lower()
            assert "access_token" not in body
            assert "refresh_token" not in body
            assert "bearer" not in body


class TestDemoModeCannotBypassAuthentication:
    @pytest.mark.usefixtures("demo_enabled")
    def test_protected_case_route_still_requires_auth(self, client):
        assert client.get("/api/cases/active").status_code in (401, 403)

    @pytest.mark.usefixtures("demo_enabled")
    def test_admin_route_still_requires_admin(self, client):
        assert client.get("/api/admin/overview").status_code in (401, 403)

    @pytest.mark.usefixtures("demo_enabled")
    def test_login_without_credentials_still_rejected(self, client):
        resp = client.post("/api/auth/login", json={"identifier": "demo@example.com", "password": ""})
        assert resp.status_code in (400, 401, 422)

    @pytest.mark.usefixtures("demo_enabled")
    def test_demo_module_has_no_persistence_or_privilege_imports(self):
        """Structural guard: the demo module cannot reach private data by construction."""
        source = Path("app/routers/demo.py").read_text(encoding="utf-8")
        forbidden = (
            "from app.database",
            "import app.database",
            "get_db_cursor",
            "get_db_connection",
            "auth_service",
            "case_intelligence_service",
            "video_evidence_service",
            "lawyer_service",
            "citizen_service",
            "psycopg2",
        )
        for marker in forbidden:
            assert marker not in source, f"demo router must not depend on {marker!r}"
