"""
Vidhik Platform - Demo Mode Configuration
=========================================
A deliberately narrow, opt-in switch that exposes a read-only demonstration
surface containing **only hardcoded synthetic data**.

Design rules (enforced by tests):
- Disabled unless ``VIDHIK_DEMO_MODE`` is explicitly truthy.
- Never grants a session, token, or privileged account.
- Never provides an authentication bypass for existing API routes.
- Never reads the database or user records: the demo module imports no
  persistence layer and returns literal Python data.
"""

import os

_TRUTHY = {"true", "1", "yes", "on"}


def is_demo_mode_enabled() -> bool:
    """Returns True only when demo mode is explicitly switched on."""
    raw = (os.getenv("VIDHIK_DEMO_MODE", "") or "").strip().lower()
    return raw in _TRUTHY
