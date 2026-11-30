from rest_framework import serializers, viewsets
from apps.accounts.permissions import TakmirOnly
from .models import AuditLog

class AuditLogSerializer(serializers.ModelSerializer):
    class Meta:
        model = AuditLog
        fields = "__all__"

class AuditLogViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = AuditLog.objects.select_related("actor")
    serializer_class = AuditLogSerializer
    permission_classes = [TakmirOnly]
    search_fields = ["action", "object_type", "object_id", "reason"]
