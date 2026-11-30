from django.db import transaction
from django.db.models import Sum
from django.shortcuts import get_object_or_404
from django.utils import timezone
from rest_framework import serializers, viewsets
from rest_framework.decorators import action
from rest_framework.permissions import AllowAny
from rest_framework.response import Response

from apps.accounts.permissions import MosqueStaffOnly, TakmirOnly
from apps.donations.models import Donation
from apps.expenses.models import Expense
from common.audit import record_audit
from .models import Report
from .serializers import ReportSerializer


class ReportViewSet(viewsets.ModelViewSet):
    serializer_class = ReportSerializer
    filterset_fields = ["status"]
    http_method_names = ["get", "post", "patch", "head", "options"]

    def get_permissions(self):
        if self.action in ("approve", "publish"):
            return [TakmirOnly()]
        if self.action == "public_list" or self.request.method in (
            "GET",
            "HEAD",
            "OPTIONS",
        ):
            return [AllowAny()]
        return [MosqueStaffOnly()]

    def get_queryset(self):
        user = self.request.user
        if getattr(user, "is_authenticated", False) and user.role in {
            "TAKMIR",
            "MARBOT",
        }:
            return Report.objects.all()
        return Report.objects.filter(status=Report.Status.PUBLISHED)

    @transaction.atomic
    def perform_create(self, serializer):
        start = serializer.validated_data["period_start"]
        end = serializer.validated_data["period_end"]
        income = Donation.objects.filter(
            status=Donation.Status.ACTIVE,
            donation_type=Donation.Type.MONEY,
            donated_at__range=(start, end),
        ).aggregate(total=Sum("amount"))["total"] or 0
        expense = Expense.objects.filter(
            status=Expense.Status.ACTIVE,
            spent_at__range=(start, end),
        ).aggregate(total=Sum("amount"))["total"] or 0
        report = serializer.save(total_income=income, total_expense=expense)
        record_audit(self.request.user, "report.created", report)

    @transaction.atomic
    def perform_update(self, serializer):
        report = get_object_or_404(
            Report.objects.select_for_update(),
            pk=self.get_object().pk,
        )
        if report.status != Report.Status.DRAFT:
            raise serializers.ValidationError(
                {"status": "Hanya draft yang dapat diubah."}
            )
        report = serializer.save()
        income = Donation.objects.filter(
            status=Donation.Status.ACTIVE,
            donation_type=Donation.Type.MONEY,
            donated_at__range=(report.period_start, report.period_end),
        ).aggregate(total=Sum("amount"))["total"] or 0
        expense = Expense.objects.filter(
            status=Expense.Status.ACTIVE,
            spent_at__range=(report.period_start, report.period_end),
        ).aggregate(total=Sum("amount"))["total"] or 0
        report.total_income = income
        report.total_expense = expense
        report.save(update_fields=["total_income", "total_expense", "updated_at"])
        record_audit(self.request.user, "report.updated", report)

    @action(detail=False, methods=["get"], url_path="public")
    def public_list(self, request):
        queryset = self.filter_queryset(
            Report.objects.filter(status=Report.Status.PUBLISHED)
        )
        page = self.paginate_queryset(queryset)
        if page is not None:
            return self.get_paginated_response(ReportSerializer(page, many=True).data)
        return Response(ReportSerializer(queryset, many=True).data)

    @action(detail=True, methods=["post"])
    @transaction.atomic
    def approve(self, request, pk=None):
        report = get_object_or_404(Report.objects.select_for_update(), pk=pk)
        if report.status != Report.Status.DRAFT:
            raise serializers.ValidationError(
                {"status": "Hanya draft yang dapat disetujui."}
            )
        report.status = Report.Status.APPROVED
        report.save(update_fields=["status", "updated_at"])
        record_audit(request.user, "report.approved", report)
        return Response(ReportSerializer(report).data)

    @action(detail=True, methods=["post"])
    @transaction.atomic
    def publish(self, request, pk=None):
        report = get_object_or_404(Report.objects.select_for_update(), pk=pk)
        if report.status != Report.Status.APPROVED:
            raise serializers.ValidationError(
                {"status": "Laporan harus disetujui sebelum dipublikasikan."}
            )
        report.status = Report.Status.PUBLISHED
        report.published_at = timezone.now()
        report.save(update_fields=["status", "published_at", "updated_at"])
        record_audit(request.user, "report.published", report)
        return Response(ReportSerializer(report).data)
