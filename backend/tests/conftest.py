"""
Pytest configuration for Vidhik backend test suite.
Sets an explicit test-only JWT_SECRET_KEY before test modules import app.core.security.
"""

import os

_JWT_PLACEHOLDERS = {
    "",
    "vidhik-production-jwt-signed-token-secret-replace-with-64-char-hex",
    "vidhik-production-jwt-signed-token-secret-2026-secure-key",
    "change-me-in-production-use-a-strong-random-secret",
}

if (os.getenv("JWT_SECRET_KEY") or "").strip() in _JWT_PLACEHOLDERS:
    os.environ["JWT_SECRET_KEY"] = "pytest-vidhik-test-jwt-secret-key-0123456789abcdef0123456789abcdef"
