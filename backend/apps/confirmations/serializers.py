from rest_framework import serializers
from .models import DonationConfirmation

class DonationConfirmationSerializer(serializers.ModelSerializer):
    class Meta:
        model = DonationConfirmation
        fields = "__all__"
        read_only_fields = [
            "status",
            "rejection_reason",
            "created_at",
            "verified_by",
            "reviewed_at",
        ]

    def validate_amount(self, value):
        if value <= 0:
            raise serializers.ValidationError("Jumlah transfer harus lebih dari nol.")
        return value
