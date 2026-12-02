from rest_framework import serializers

from .models import CashAccount, CashMovement


class CashMovementSerializer(serializers.ModelSerializer):
    class Meta:
        model = CashMovement
        fields = [
            "id",
            "direction",
            "amount",
            "source",
            "source_id",
            "description",
            "created_at",
        ]


class CashAccountSerializer(serializers.ModelSerializer):
    class Meta:
        model = CashAccount
        fields = ["code", "name", "balance", "updated_at"]


class PublicCashMovementSerializer(serializers.ModelSerializer):
    class Meta:
        model = CashMovement
        fields = ["direction", "amount", "created_at"]
