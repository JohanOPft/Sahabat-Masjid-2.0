from rest_framework import serializers

from .models import Expense


class ExpenseSerializer(serializers.ModelSerializer):
    class Meta:
        model = Expense
        fields = "__all__"
        read_only_fields = ["status", "cancellation_reason"]

    def validate_amount(self, value):
        if value <= 0:
            raise serializers.ValidationError("Jumlah pengeluaran harus lebih dari nol.")
        return value


class PublicExpenseSerializer(serializers.ModelSerializer):
    class Meta:
        model = Expense
        fields = ["id", "description", "category", "amount", "spent_at"]
