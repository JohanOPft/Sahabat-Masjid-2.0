import uuid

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
            getattr(self.instance, "donation_type", DonationConfirmation.DonationType.MONEY),
        )
        description = attrs.get(
            "description", getattr(self.instance, "description", "")
        ).strip()
        if donation_type == DonationConfirmation.DonationType.MONEY:
            amount = attrs.get("amount", getattr(self.instance, "amount", 0))
            if amount <= 0:
                raise serializers.ValidationError(
                    {"amount": "Nominal donasi harus lebih dari nol."}
                )
            if not attrs.get("payment_method"):
                attrs["payment_method"] = DonationConfirmation.PaymentMethod.TRANSFER
            request = self.context.get("request")
            if request is not None and not request.user.is_authenticated:
                if attrs.get("payment_method") != DonationConfirmation.PaymentMethod.QRIS:
                    raise serializers.ValidationError(
                        {"payment_method": "Donasi uang publik hanya menerima QRIS."}
                    )
                if not attrs.get("proof"):
                    raise serializers.ValidationError(
                        {"proof": "Bukti pembayaran berupa gambar wajib diunggah."}
                    )
        elif donation_type in (
            DonationConfirmation.DonationType.GOODS,
            DonationConfirmation.DonationType.SERVICE,
        ):
            estimated_value = attrs.get(
                "estimated_value", getattr(self.instance, "estimated_value", 0)
            )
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
        elif donation_type == DonationConfirmation.DonationType.FOOD:
            portion_count = attrs.get(
                "portion_count", getattr(self.instance, "portion_count", None)
            )
            if not description:
                raise serializers.ValidationError(
                    {"description": "Deskripsi makanan wajib diisi."}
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
        if not validated_data.get("reference_code"):
            validated_data["reference_code"] = f"PUB-{uuid.uuid4().hex[:20].upper()}"
        return super().create(validated_data)
