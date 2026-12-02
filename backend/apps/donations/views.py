from django.db import transaction
from django.shortcuts import get_object_or_404
from rest_framework import serializers, viewsets
from rest_framework.decorators import action
from rest_framework.permissions import AllowAny
from rest_framework.response import Response

from apps.accounts.permissions import MosqueStaffOnly, TakmirOnly
from apps.cash_management.models import CashMovement
from apps.cash_management.services import record_movement
from common.audit import record_audit
from .models import Donation
from .serializers import DonationSerializer, PublicDonationSerializer


class DonationViewSet(viewsets.ModelViewSet):
    queryset = Donation.objects.all()
    serializer_class = DonationSerializer
    permission_classes = [MosqueStaffOnly]
    http_method_names = ["get", "post", "head", "options"]
    filterset_fields = ["donation_type", "status", "donated_at"]
    search_fields = ["donor_name", "description"]
    ordering_fields = ["donated_at", "created_at", "amount"]

    def get_permissions(self):
        if self.action == "public_list":
            return [AllowAny()]
        if self.action == "cancel":
            return [TakmirOnly()]
        return super().get_permissions()

    @action(detail=False, methods=["get"], url_path="public")
    def public_list(self, request):
        queryset = Donation.objects.filter(status=Donation.Status.ACTIVE)
        queryset = self.filter_queryset(queryset)
        page = self.paginate_queryset(queryset)
        if page is not None:
            return self.get_paginated_response(
                PublicDonationSerializer(page, many=True).data
            )
        return Response(PublicDonationSerializer(queryset, many=True).data)

    @transaction.atomic
    def perform_create(self, serializer):
        donation = serializer.save()
        if donation.donation_type == Donation.Type.MONEY and donation.amount > 0:
            record_movement(
                direction=CashMovement.Direction.IN,
                amount=donation.amount,
                source="donation",
                source_id=donation.pk,
                description=f"Donasi: {donation.description or donation.donor_name or 'Anonim'}",
                actor=self.request.user,
            )
        record_audit(self.request.user, "donation.created", donation)

    @action(detail=True, methods=["post"])
    @transaction.atomic
    def cancel(self, request, pk=None):
        donation = get_object_or_404(
            Donation.objects.select_for_update(),
            pk=pk,
        )
        reason = request.data.get("reason", "").strip()
        if not reason:
            raise serializers.ValidationError(
                {"reason": "Alasan pembatalan wajib diisi."}
            )
        if donation.status == Donation.Status.CANCELLED:
            raise serializers.ValidationError(
                {"status": "Donasi ini sudah dibatalkan."}
            )
        donation.status = Donation.Status.CANCELLED
        donation.cancellation_reason = reason
        donation.save(update_fields=["status", "cancellation_reason", "updated_at"])
        if donation.donation_type == Donation.Type.MONEY and donation.amount > 0:
            try:
                record_movement(
                    direction=CashMovement.Direction.OUT,
                    amount=donation.amount,
                    source="donation_cancellation",
                    source_id=donation.pk,
                    idempotency_key=f"donation-cancel:{donation.pk}",
                    description=f"Pembatalan donasi {donation.pk}",
                    actor=request.user,
                )
            except ValueError as exc:
                raise serializers.ValidationError({"detail": str(exc)}) from exc
        record_audit(request.user, "donation.cancelled", donation, reason=reason)
        return Response(DonationSerializer(donation).data)
