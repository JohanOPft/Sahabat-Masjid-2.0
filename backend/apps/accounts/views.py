from django.contrib.auth import get_user_model
from django.db import transaction
from rest_framework import viewsets
from common.audit import record_audit
from .permissions import TakmirOnly
from .serializers import UserSerializer

User = get_user_model()

class UserViewSet(viewsets.ModelViewSet):
    queryset = User.objects.all()
    serializer_class = UserSerializer
    permission_classes = [TakmirOnly]
    http_method_names = ["get", "post", "patch", "head", "options"]

    @transaction.atomic
    def perform_create(self, serializer):
        user = serializer.save()
        record_audit(self.request.user, "account.created", user)

    @transaction.atomic
    def perform_update(self, serializer):
        user = serializer.save()
        record_audit(self.request.user, "account.updated", user)
