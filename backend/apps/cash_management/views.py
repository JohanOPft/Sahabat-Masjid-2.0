from rest_framework import generics

from apps.accounts.permissions import MosqueStaffOnly, TakmirOnly
from .models import CashAccount, CashMovement
from .serializers import CashAccountSerializer, CashMovementSerializer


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
