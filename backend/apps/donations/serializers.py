from rest_framework import serializers

from .models import Donation


class DonationSerializer(serializers.ModelSerializer):
    class Meta:
        model = Donation
        fields = "__all__"
        read_only_fields = ["status", "cancellation_reason", "confirmation"]

    def validate_amount(self, value):
        if value < 0 or value != value.to_integral_value():
            raise serializers.ValidationError("Jumlah harus berupa bilangan bulat nonnegatif.")
        return value

    def validate_estimated_value(self, value):
        if value < 0 or value != value.to_integral_value():
            raise serializers.ValidationError("Nilai taksiran harus berupa bilangan bulat nonnegatif.")
        return value

    def validate(self, attrs):
        donation_type = attrs.get(
            "donation_type",
            getattr(self.instance, "donation_type", None),
        )
        amount = attrs.get("amount", getattr(self.instance, "amount", 0))
        if donation_type == Donation.Type.MONEY and amount <= 0:
            raise serializers.ValidationError(
                {"amount": "Donasi uang harus lebih dari nol."}
            )
        return attrs

    def create(self, validated_data):
        if not validated_data.get("donor_name"):
            validated_data["is_anonymous"] = True
        return super().create(validated_data)
