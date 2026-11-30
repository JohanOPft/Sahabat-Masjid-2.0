from datetime import date
from decimal import Decimal

from django.contrib.auth import get_user_model
from rest_framework.test import APITestCase

from apps.audit.models import AuditLog
from apps.cash_management.models import CashAccount, CashMovement
from apps.confirmations.models import DonationConfirmation
from apps.donations.models import Donation
from apps.expenses.models import Expense
from apps.reports.models import Report


class FinancialWorkflowTests(APITestCase):
    def setUp(self):
        user_model = get_user_model()
        self.takmir = user_model.objects.create_user(
            username="takmir-test",
            password="secret-pass-123",
            role="TAKMIR",
        )
        self.marbot = user_model.objects.create_user(
            username="marbot-test",
            password="secret-pass-123",
            role="MARBOT",
        )
        self.today = date(2026, 11, 27)

    def _donation_payload(self, **overrides):
        return {
            "donor_name": "Hamba Allah",
            "donation_type": "MONEY",
            "amount": "1000",
            "estimated_value": "0",
            "description": "Donasi kas",
            "donated_at": self.today.isoformat(),
            **overrides,
        }

    def test_donations_are_private_and_cancellation_is_audited(self):
        response = self.client.get("/api/v1/donations/")
        self.assertIn(response.status_code, (401, 403))

        self.client.force_authenticate(self.marbot)
        invalid_amount = self.client.post(
            "/api/v1/donations/",
            self._donation_payload(amount="1000.50"),
            format="json",
        )
        self.assertEqual(invalid_amount.status_code, 400)

        response = self.client.post(
            "/api/v1/donations/",
            self._donation_payload(donor_name=""),
            format="json",
        )
        self.assertEqual(response.status_code, 201)
        donation = Donation.objects.get(pk=response.data["id"])
        self.assertTrue(donation.is_anonymous)
        self.assertEqual(CashAccount.objects.get(code="main").balance, Decimal("1000"))
        self.assertEqual(CashMovement.objects.count(), 1)

        response = self.client.post(
            f"/api/v1/donations/{donation.pk}/cancel/",
            {"reason": "Salah catat"},
            format="json",
        )
        self.assertIn(response.status_code, (401, 403))

        self.client.force_authenticate(self.takmir)
        response = self.client.post(
            f"/api/v1/donations/{donation.pk}/cancel/",
            {"reason": "Salah catat"},
            format="json",
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(CashAccount.objects.get(code="main").balance, Decimal("0"))
        self.assertEqual(AuditLog.objects.filter(action="donation.cancelled").count(), 1)

    def test_expense_requires_available_cash_and_updates_ledger(self):
        self.client.force_authenticate(self.marbot)
        response = self.client.post(
            "/api/v1/expenses/",
            {
                "description": "Pembelian alat",
                "category": "Operasional",
                "amount": "1500",
                "spent_at": self.today.isoformat(),
            },
            format="json",
        )
        self.assertEqual(response.status_code, 400)
        self.assertEqual(Expense.objects.count(), 0)

        self.client.post(
            "/api/v1/donations/",
            self._donation_payload(amount="2000"),
            format="json",
        )
        response = self.client.post(
            "/api/v1/expenses/",
            {
                "description": "Pembelian alat",
                "category": "Operasional",
                "amount": "1500",
                "spent_at": self.today.isoformat(),
            },
            format="json",
        )
        self.assertEqual(response.status_code, 201)
        self.assertEqual(CashAccount.objects.get(code="main").balance, Decimal("500"))

    def test_confirmation_approval_creates_one_verified_donation(self):
        response = self.client.post(
            "/api/v1/donation-confirmations/",
            {
                "sender_name": "Pengirim",
                "reference_code": "UNIQUE-001",
                "amount": "3000",
                "transfer_date": self.today.isoformat(),
            },
            format="json",
        )
        self.assertEqual(response.status_code, 201)
        confirmation_id = response.data["id"]
        self.assertIn(
            self.client.get("/api/v1/donation-confirmations/").status_code,
            (401, 403),
        )

        self.client.force_authenticate(self.marbot)
        response = self.client.post(
            f"/api/v1/donation-confirmations/{confirmation_id}/approve/",
            {},
            format="json",
        )
        self.assertEqual(response.status_code, 200)
        confirmation = DonationConfirmation.objects.get(pk=confirmation_id)
        donation = Donation.objects.get(confirmation=confirmation)
        self.assertEqual(donation.amount, Decimal("3000"))
        self.assertEqual(CashAccount.objects.get(code="main").balance, Decimal("3000"))
        self.assertEqual(
            self.client.post(
                f"/api/v1/donation-confirmations/{confirmation_id}/approve/",
                {},
                format="json",
            ).status_code,
            400,
        )

    def test_report_requires_takmir_approval_before_publication(self):
        self.client.force_authenticate(self.marbot)
        response = self.client.post(
            "/api/v1/reports/",
            {
                "title": "Laporan November",
                "period_start": "2026-11-01",
                "period_end": self.today.isoformat(),
                "notes": "",
            },
            format="json",
        )
        self.assertEqual(response.status_code, 201)
        report_id = response.data["id"]
        self.assertEqual(
            self.client.post(
                f"/api/v1/reports/{report_id}/publish/",
                {},
                format="json",
            ).status_code,
            403,
        )

        self.client.force_authenticate(self.takmir)
        self.assertEqual(
            self.client.post(
                f"/api/v1/reports/{report_id}/approve/",
                {},
                format="json",
            ).status_code,
            200,
        )
        self.assertEqual(
            self.client.post(
                f"/api/v1/reports/{report_id}/publish/",
                {},
                format="json",
            ).status_code,
            200,
        )
        self.assertEqual(
            self.client.get("/api/v1/reports/public/").data["count"],
            1,
        )

    def test_report_totals_come_from_active_transactions(self):
        self.client.force_authenticate(self.marbot)
        self.client.post(
            "/api/v1/donations/",
            self._donation_payload(amount="5000"),
            format="json",
        )
        self.client.post(
            "/api/v1/expenses/",
            {
                "description": "Operasional",
                "category": "Umum",
                "amount": "1500",
                "spent_at": self.today.isoformat(),
            },
            format="json",
        )
        response = self.client.post(
            "/api/v1/reports/",
            {
                "title": "Laporan November",
                "period_start": "2026-11-01",
                "period_end": self.today.isoformat(),
            },
            format="json",
        )
        self.assertEqual(response.status_code, 201)
        self.assertEqual(Decimal(response.data["total_income"]), Decimal("5000"))
        self.assertEqual(Decimal(response.data["total_expense"]), Decimal("1500"))
