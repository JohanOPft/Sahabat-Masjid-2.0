from rest_framework import generics
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.permissions import MosqueStaffOnly, TakmirOnly
from .models import CashAccount, CashMovement
from .serializers import (
    CashAccountSerializer,
    CashMovementSerializer,
    PublicCashMovementSerializer,
)


class PublicCashSummaryView(APIView):
    permission_classes = [AllowAny]

    def get(self, request):
        account, _ = CashAccount.objects.get_or_create(code="main")
        movements = CashMovement.objects.order_by("-created_at", "-pk")[:20]
        return Response(
            {
                "account": CashAccountSerializer(account).data,
                "movements": PublicCashMovementSerializer(
                    movements, many=True
                ).data,
            }
        )


class CashAccountView(generics.RetrieveAPIView):
    serializer_class = CashAccountSerializer
    permission_classes = [MosqueStaffOnly]

    def get_object(self):
        account, _ = CashAccount.objects.get_or_create(code="main")
        return account


class CashMovementListView(generics.ListAPIView):
    serializer_class = CashMovementSerializer
    permission_classes = [TakmirOnly]
    queryset = CashMovement.objects.select_related("account", "created_by")
