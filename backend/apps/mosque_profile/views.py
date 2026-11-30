from django.db import transaction
from rest_framework import viewsets
from rest_framework.permissions import AllowAny
from apps.accounts.permissions import TakmirOnly
from common.audit import record_audit
from .models import MosqueProfile
from .serializers import MosqueProfileSerializer

class MosqueProfileViewSet(viewsets.ModelViewSet):
    queryset = MosqueProfile.objects.all()
    serializer_class = MosqueProfileSerializer
    http_method_names = ["get", "put", "patch", "head", "options"]

    def get_permissions(self):
        if self.request.method in ("GET", "HEAD", "OPTIONS"):
            return [AllowAny()]
        return [TakmirOnly()]

    @transaction.atomic
    def perform_create(self, serializer):
        profile = serializer.save()
        record_audit(self.request.user, "mosque_profile.created", profile)

    @transaction.atomic
    def perform_update(self, serializer):
        profile = serializer.save()
        record_audit(self.request.user, "mosque_profile.updated", profile)
