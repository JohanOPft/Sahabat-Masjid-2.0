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
from .models import Expense
from .serializers import ExpenseSerializer, PublicExpenseSerializer


class ExpenseViewSet(viewsets.ModelViewSet):
    queryset = Expense.objects.select_related("activity")
    serializer_class = ExpenseSerializer
    permission_classes = [MosqueStaffOnly]
    http_method_names = ["get", "post", "head", "options"]
    filterset_fields = ["category", "status", "activity", "spent_at"]
    search_fields = ["description", "category"]
    ordering_fields = ["spent_at", "created_at", "amount"]

    def get_permissions(self):
        if self.action == "cancel":
            return [TakmirOnly()]
        return super().get_permissions()

    @action(
        detail=False,
        methods=["get"],
        url_path="public",
        permission_classes=[AllowAny],
    )
    def public_list(self, request):
        queryset = Expense.objects.filter(status=Expense.Status.ACTIVE).order_by(
            "-spent_at", "-created_at"
        )
        page = self.paginate_queryset(queryset)
        if page is not None:
            data = PublicExpenseSerializer(page, many=True).data
            return self.get_paginated_response(data)
        return Response(PublicExpenseSerializer(queryset, many=True).data)

    @transaction.atomic
    def perform_create(self, serializer):
        expense = serializer.save()
        try:
            record_movement(
                direction=CashMovement.Direction.OUT,
                amount=expense.amount,
                source="expense",
                source_id=expense.pk,
                description=expense.description,
                actor=self.request.user,
            )
        except ValueError as exc:
            raise serializers.ValidationError({"amount": str(exc)}) from exc
        record_audit(self.request.user, "expense.created", expense)

    @action(detail=True, methods=["post"])
    @transaction.atomic
    def cancel(self, request, pk=None):
        expense = get_object_or_404(
            Expense.objects.select_for_update(),
            pk=pk,
        )
        reason = request.data.get("reason", "").strip()
        if not reason:
            raise serializers.ValidationError(
                {"reason": "Alasan pembatalan wajib diisi."}
            )
        if expense.status == Expense.Status.CANCELLED:
            raise serializers.ValidationError(
                {"status": "Pengeluaran ini sudah dibatalkan."}
            )
        expense.status = Expense.Status.CANCELLED
        expense.cancellation_reason = reason
        expense.save(update_fields=["status", "cancellation_reason", "updated_at"])
        record_movement(
            direction=CashMovement.Direction.IN,
            amount=expense.amount,
            source="expense_cancellation",
            source_id=expense.pk,
            idempotency_key=f"expense-cancel:{expense.pk}",
            description=f"Pembatalan pengeluaran {expense.pk}",
            actor=request.user,
        )
        record_audit(request.user, "expense.cancelled", expense, reason=reason)
        return Response(ExpenseSerializer(expense).data)
