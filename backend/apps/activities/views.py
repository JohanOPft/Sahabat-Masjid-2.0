from django.db import transaction
from rest_framework import viewsets
from rest_framework.permissions import AllowAny
from apps.accounts.permissions import MosqueStaffOnly
from common.audit import record_audit
from .models import Activity
from .serializers import ActivitySerializer

class ActivityViewSet(viewsets.ModelViewSet):
    serializer_class = ActivitySerializer
    filterset_fields = ["is_published"]
    search_fields = ["name", "location", "responsible_person"]
    ordering_fields = ["start_at", "created_at"]
    http_method_names = ["get", "post", "patch", "head", "options"]

    def get_permissions(self):
        if self.request.method in ("GET", "HEAD", "OPTIONS"):
            return [AllowAny()]
        return [MosqueStaffOnly()]

    def get_queryset(self):
        user = self.request.user
        if (
            getattr(user, "is_authenticated", False)
            and user.role in {"TAKMIR", "MARBOT"}
        ):
            return Activity.objects.all()
        return Activity.objects.filter(is_published=True)

    @transaction.atomic
    def perform_create(self, serializer):
        activity = serializer.save()
        record_audit(self.request.user, "activity.created", activity)

    @transaction.atomic
    def perform_update(self, serializer):
        activity = serializer.save()
        record_audit(self.request.user, "activity.updated", activity)
