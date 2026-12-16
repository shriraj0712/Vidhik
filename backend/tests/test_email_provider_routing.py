"""
Tests for EmailSmsService provider routing, logging fallback, mock domain behavior,
and Resend HTTP error handling without requiring a real email provider.
"""

import os
from unittest.mock import patch
import pytest
from fastapi.testclient import TestClient

from app.main import app
from app.services.email_sms_service import EmailSmsService


def _reset_email_env():
    for k in (
        "EMAIL_PROVIDER",
        "RESEND_API_KEY",
        "SENDGRID_API_KEY",
        "SMTP_HOST",
        "SMTP_USER",
        "SMTP_PASSWORD",
        "SMTP_FROM_EMAIL",
        "RESEND_FROM_EMAIL",
        "APP_ENV",
    ):
        os.environ.pop(k, None)


@pytest.fixture(autouse=True)
def clean_env():
    _reset_email_env()
    yield
    _reset_email_env()


class TestEmailProviderRouting:
    """Verify that send_otp_email routes to the correct provider and never fakes success."""

    def test_log_provider_always_returns_false_for_real_domains(self):
        os.environ["EMAIL_PROVIDER"] = "log"
        # The log provider is not a delivery channel; real external domains must not succeed.
        assert EmailSmsService.send_otp_email("user@realdomain.com", "123456") is False

    def test_unsupported_provider_returns_false(self):
        os.environ["EMAIL_PROVIDER"] = "unknown"
        assert EmailSmsService.send_otp_email("user@example.com", "123456") is False

    def test_smtp_missing_credentials_returns_false(self):
        os.environ["EMAIL_PROVIDER"] = "smtp"
        os.environ["SMTP_HOST"] = "smtp.example.com"
        os.environ["SMTP_USER"] = "user"
        # SMTP_PASSWORD intentionally missing
        assert EmailSmsService.send_otp_email("user@example.com", "123456") is False

    def test_smtp_password_short_circuit_with_missing_fields(self):
        os.environ["EMAIL_PROVIDER"] = "smtp"
        os.environ["SMTP_HOST"] = "smtp.example.com"
        os.environ["SMTP_PASSWORD"] = "secret"
        # SMTP_USER missing
        assert EmailSmsService.send_otp_email("user@example.com", "123456") is False

    def test_resend_with_missing_api_key_returns_false(self):
        os.environ["EMAIL_PROVIDER"] = "resend"
        assert EmailSmsService.send_otp_email("user@example.com", "123456") is False

    def test_sendgrid_with_missing_api_key_returns_false(self):
        os.environ["EMAIL_PROVIDER"] = "sendgrid"
        assert EmailSmsService.send_otp_email("user@example.com", "123456") is False

    def test_mock_internal_domains_succeed_in_development_without_network(self):
        """Internal mock domains succeed via the safe local no-op path only when no
        real email provider credentials are configured. The old assertion tried to use
        SMTP credentials for that, which is no longer the supported path."""
        os.environ["APP_ENV"] = "development"
        os.environ["EMAIL_PROVIDER"] = "smtp"
        os.environ["SMTP_FROM_EMAIL"] = "no-reply@vidhik.ai"

        for domain in ("vidhik.ai", "example.com", "example.org", "test.local"):
            assert EmailSmsService.send_otp_email(f"user@{domain}", "123456") is True

    def test_real_external_domain_requires_provider_success(self):
        os.environ["APP_ENV"] = "development"
        os.environ["EMAIL_PROVIDER"] = "smtp"
        os.environ["SMTP_HOST"] = "smtp.gmail.com"
        os.environ["SMTP_USER"] = "user"
        os.environ["SMTP_PASSWORD"] = "pass"
        os.environ["SMTP_FROM_EMAIL"] = "no-reply@vidhik.ai"

        with patch("app.services.email_sms_service.smtplib.SMTP") as smtp_mock:
            fake_server = smtp_mock.return_value.__enter__.return_value
            fake_server.ehlo.return_value = (250, [])
            fake_server.starttls.return_value = (220, [])
            fake_server.login.return_value = (235, [])
            fake_server.sendmail.return_value = {}
            fake_server.quit.return_value = None

            assert EmailSmsService.send_otp_email("user@real.com", "123456") is True

    def test_smtp_connection_failure_returns_false(self):
        os.environ["APP_ENV"] = "development"
        os.environ["EMAIL_PROVIDER"] = "smtp"
        os.environ["SMTP_HOST"] = "smtp.gmail.com"
        os.environ["SMTP_USER"] = "user"
        os.environ["SMTP_PASSWORD"] = "pass"
        os.environ["SMTP_FROM_EMAIL"] = "no-reply@vidhik.ai"

        with patch("app.services.email_sms_service.smtplib.SMTP", side_effect=OSError("Network is unreachable")):
            assert EmailSmsService.send_otp_email("user@real.com", "123456") is False

    def test_resend_http_401_returns_false(self):
        os.environ["EMAIL_PROVIDER"] = "resend"
        os.environ["RESEND_API_KEY"] = "re_invalid_key"
        os.environ["SMTP_FROM_EMAIL"] = "no-reply@vidhik.ai"

        class FakeResponse:
            status_code = 401
            text = "Invalid API key"

        with patch("httpx.Client") as client_cls:
            instance = client_cls.return_value.__enter__.return_value
            instance.post.return_value = FakeResponse()
            assert EmailSmsService.send_otp_email("user@real.com", "123456") is False

    def test_resend_http_403_returns_false(self):
        os.environ["EMAIL_PROVIDER"] = "resend"
        os.environ["RESEND_API_KEY"] = "re_valid_format_key"
        os.environ["SMTP_FROM_EMAIL"] = "no-reply@vidhik.ai"

        class FakeResponse:
            status_code = 403
            text = "Forbidden"

        with patch("httpx.Client") as client_cls:
            instance = client_cls.return_value.__enter__.return_value
            instance.post.return_value = FakeResponse()
            assert EmailSmsService.send_otp_email("user@real.com", "123456") is False

    def test_resend_uses_resend_from_email_override(self):
        """Resend requires a From address on a verified domain; the override keeps
        SMTP settings untouched while allowing onboarding@resend.dev."""
        os.environ["EMAIL_PROVIDER"] = "resend"
        os.environ["RESEND_API_KEY"] = "re_valid_key"
        os.environ["SMTP_FROM_EMAIL"] = "no-reply@unverified-domain.test"
        os.environ["RESEND_FROM_EMAIL"] = "onboarding@resend.dev"

        class FakeResponse:
            status_code = 200
            text = "OK"

        with patch("httpx.Client") as client_cls:
            instance = client_cls.return_value.__enter__.return_value
            instance.post.return_value = FakeResponse()
            assert EmailSmsService.send_otp_email("user@real.com", "123456") is True
            payload = instance.post.call_args.kwargs["json"]
            assert "onboarding@resend.dev" in payload["from"]
            assert "unverified-domain.test" not in payload["from"]

    def test_resend_http_200_returns_true(self):
        os.environ["EMAIL_PROVIDER"] = "resend"
        os.environ["RESEND_API_KEY"] = "re_valid_key"
        os.environ["SMTP_FROM_EMAIL"] = "no-reply@vidhik.ai"

        class FakeResponse:
            status_code = 200
            text = "OK"

        with patch("httpx.Client") as client_cls:
            instance = client_cls.return_value.__enter__.return_value
            instance.post.return_value = FakeResponse()
            assert EmailSmsService.send_otp_email("user@real.com", "123456") is True

    def test_sendgrid_http_202_returns_true(self):
        os.environ["EMAIL_PROVIDER"] = "sendgrid"
        os.environ["SENDGRID_API_KEY"] = "SG.validkey"
        os.environ["SMTP_FROM_EMAIL"] = "no-reply@vidhik.ai"

        class FakeResponse:
            status_code = 202
            text = "Accepted"

        with patch("httpx.Client") as client_cls:
            instance = client_cls.return_value.__enter__.return_value
            instance.post.return_value = FakeResponse()
            assert EmailSmsService.send_otp_email("user@real.com", "123456") is True

    def test_sendgrid_http_403_returns_false(self):
        os.environ["EMAIL_PROVIDER"] = "sendgrid"
        os.environ["SENDGRID_API_KEY"] = "SG.validkey"
        os.environ["SMTP_FROM_EMAIL"] = "no-reply@vidhik.ai"

        class FakeResponse:
            status_code = 403
            text = "Forbidden"

        with patch("httpx.Client") as client_cls:
            instance = client_cls.return_value.__enter__.return_value
            instance.post.return_value = FakeResponse()
            assert EmailSmsService.send_otp_email("user@real.com", "123456") is False

    def test_email_provider_respects_explicit_resend_over_smtp(self):
        os.environ["EMAIL_PROVIDER"] = "resend"
        os.environ["RESEND_API_KEY"] = "re_key"
        os.environ["SMTP_HOST"] = "smtp.gmail.com"
        os.environ["SMTP_USER"] = "user"
        os.environ["SMTP_PASSWORD"] = "pass"
        os.environ["SMTP_FROM_EMAIL"] = "no-reply@vidhik.ai"

        smtp_called = {"ok": False}

        def fake_smtp(*args, **kwargs):
            smtp_called["ok"] = True
            raise OSError("should not be used")

        with patch("app.services.email_sms_service.smtplib.SMTP", side_effect=fake_smtp):
            class FakeResponse:
                status_code = 200
                text = "OK"

            with patch("httpx.Client") as client_cls:
                instance = client_cls.return_value.__enter__.return_value
                instance.post.return_value = FakeResponse()
                assert EmailSmsService.send_otp_email("user@real.com", "123456") is True
                assert smtp_called["ok"] is False

    def test_security_alert_email_uses_same_dispatch_routing(self):
        os.environ["EMAIL_PROVIDER"] = "resend"
        os.environ["RESEND_API_KEY"] = "re_key"
        os.environ["SMTP_FROM_EMAIL"] = "no-reply@vidhik.ai"

        class FakeResponse:
            status_code = 200
            text = "OK"

        with patch("httpx.Client") as client_cls:
            instance = client_cls.return_value.__enter__.return_value
            instance.post.return_value = FakeResponse()
            assert EmailSmsService.send_security_alert_email(
                to_email="user@real.com",
                user_name="N",
                alert_type="ACCOUNT_LOCKED",
                title="Locked",
                description="desc",
                device="x",
                location="x",
                ip_address="127.0.0.1",
            ) is True
