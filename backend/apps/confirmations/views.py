from django.db import transaction
from django.shortcuts import get_object_or_404
from django.utils import timezone
from rest_framework import serializers, viewsets
from rest_framework.decorators import action
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.throttling import ScopedRateThrottle

from apps.accounts.permissions import MosqueStaffOnly
from apps.cash_management.models import CashMovement
from apps.cash_management.services import record_movement
from apps.donations.models import Donation
from common.audit import record_audit
from .models import DonationConfirmation
from .serializers import DonationConfirmationSerializer


class DonationConfirmationViewSet(viewsets.ModelViewSet):
    queryset = DonationConfirmation.objects.select_related("verified_by")
    serializer_class = DonationConfirmationSerializer
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = "public_confirmation"
    http_method_names = ["get", "post", "head", "options"]

    def get_permissions(self):
        if self.action == "create":
            return [AllowAny()]
        return [MosqueStaffOnly()]

    def perform_create(self, serializer):
        serializer.save()

    @action(detail=True, methods=["post"])
    @transaction.atomic
    def approve(self, request, pk=None):
        confirmation = get_object_or_404(
            DonationConfirmation.objects.select_for_update(),
            pk=pk,
        )
        if confirmation.status != DonationConfirmation.Status.PENDING:
            raise serializers.ValidationError(
                {"status": "Konfirmasi ini sudah ditinjau."}
            )
        donation = Donation.objects.create(
            donor_name=confirmation.sender_name,
            is_anonymous=not confirmation.sender_name,
            donation_type=confirmation.donation_type,
            amount=confirmation.amount,
            estimated_value=confirmation.estimated_value,
            description=confirmation.description
            or f"Donasi terverifikasi {confirmation.reference_code}",
            payment_method=confirmation.payment_method,
            portion_count=confirmation.portion_count,
            activity=confirmation.activity,
            donated_at=confirmation.transfer_date,
            confirmation=confirmation,
        )
        if donation.donation_type == Donation.Type.MONEY:
            record_movement(
                direction=CashMovement.Direction.IN,
                amount=donation.amount,
                source="donation",
                source_id=donation.pk,
                description=donation.description,
                actor=request.user,
            )
        confirmation.status = DonationConfirmation.Status.VERIFIED
        confirmation.verified_by = request.user
        confirmation.reviewed_at = timezone.now()
        confirmation.save(
            update_fields=["status", "verified_by", "reviewed_at"]
        )
        record_audit(request.user, "confirmation.approved", confirmation)
        record_audit(request.user, "donation.created_from_confirmation", donation)
        return Response(DonationConfirmationSerializer(confirmation).data)

    @action(detail=True, methods=["post"])
    @transaction.atomic
    def reject(self, request, pk=None):
        confirmation = get_object_or_404(
            DonationConfirmation.objects.select_for_update(),
            pk=pk,
        )
        reason = request.data.get("reason", "").strip()
        if not reason:
            raise serializers.ValidationError(
                {"reason": "Alasan penolakan wajib diisi."}
            )
        if confirmation.status != DonationConfirmation.Status.PENDING:
            raise serializers.ValidationError(
                {"status": "Konfirmasi ini sudah ditinjau."}
            )
        confirmation.status = DonationConfirmation.Status.REJECTED
        confirmation.rejection_reason = reason
        confirmation.verified_by = request.user
        confirmation.reviewed_at = timezone.now()
        confirmation.save(
            update_fields=[
                "status",
                "rejection_reason",
                "verified_by",
                "reviewed_at",
            ]
        )
        record_audit(
            request.user,
            "confirmation.rejected",
            confirmation,
            reason=reason,
        )
        return Response(DonationConfirmationSerializer(confirmation).data)
