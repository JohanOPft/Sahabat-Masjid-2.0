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
        description = attrs.get(
            "description", getattr(self.instance, "description", "")
        ).strip()
        estimated_value = attrs.get(
            "estimated_value", getattr(self.instance, "estimated_value", 0)
        )
        if donation_type == Donation.Type.MONEY and amount <= 0:
            raise serializers.ValidationError(
                {"amount": "Donasi uang harus lebih dari nol."}
            )
        if donation_type == Donation.Type.MONEY:
            if not attrs.get("payment_method"):
                attrs["payment_method"] = Donation.PaymentMethod.CASH
        elif donation_type in (Donation.Type.GOODS, Donation.Type.SERVICE):
            if not description:
                raise serializers.ValidationError(
                    {"description": "Deskripsi barang atau jasa wajib diisi."}
                )
            if estimated_value <= 0:
                raise serializers.ValidationError(
                    {"estimated_value": "Nilai taksiran harus lebih dari nol."}
                )
            attrs["amount"] = 0
            attrs["payment_method"] = ""
            attrs["portion_count"] = None
        elif donation_type == Donation.Type.FOOD:
            if not description:
                raise serializers.ValidationError(
                    {"description": "Deskripsi makanan wajib diisi."}
                )
            portion_count = attrs.get(
                "portion_count", getattr(self.instance, "portion_count", None)
            )
            if not portion_count:
                raise serializers.ValidationError(
                    {"portion_count": "Jumlah porsi harus lebih dari nol."}
                )
            attrs["amount"] = 0
            attrs["estimated_value"] = 0
            attrs["payment_method"] = ""
        return attrs

    def create(self, validated_data):
        if not validated_data.get("donor_name"):
            validated_data["is_anonymous"] = True
        return super().create(validated_data)


class PublicDonationSerializer(serializers.ModelSerializer):
    donor_label = serializers.SerializerMethodField()

    class Meta:
        model = Donation
        fields = [
            "id",
            "donor_label",
            "donation_type",
            "amount",
            "estimated_value",
            "description",
            "payment_method",
            "portion_count",
            "activity",
            "donated_at",
        ]

    def get_donor_label(self, donation):
        if donation.is_anonymous or not donation.donor_name:
            return "Hamba Allah"
        return "Donatur"
