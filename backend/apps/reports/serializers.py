from rest_framework import serializers
from .models import Report

class ReportSerializer(serializers.ModelSerializer):
    class Meta:
        model = Report
        fields = "__all__"
        read_only_fields = [
            "status",
            "published_at",
            "total_income",
            "total_expense",
            "created_at",
            "updated_at",
        ]

    def validate(self, attrs):
        start = attrs.get("period_start", getattr(self.instance, "period_start", None))
        end = attrs.get("period_end", getattr(self.instance, "period_end", None))
        if start and end and start > end:
            raise serializers.ValidationError(
                {"period_end": "Tanggal akhir harus sama atau setelah tanggal awal."}
            )
        return attrs
