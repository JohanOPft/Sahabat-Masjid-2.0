from django.conf import settings
from django.db import models
from common.validators import validate_image_size

class DonationConfirmation(models.Model):
    class DonationType(models.TextChoices):
        MONEY = "MONEY", "Uang"
        GOODS = "GOODS", "Barang"
        SERVICE = "SERVICE", "Jasa"
        FOOD = "FOOD", "Makanan"

    class PaymentMethod(models.TextChoices):
        CASH = "CASH", "Tunai"
        TRANSFER = "TRANSFER", "Transfer"
        QRIS = "QRIS", "QRIS"

    class Status(models.TextChoices):
        PENDING = "PENDING", "Menunggu"
        VERIFIED = "VERIFIED", "Diverifikasi"
        REJECTED = "REJECTED", "Ditolak"

    sender_name = models.CharField(max_length=150, blank=True, default="")
    reference_code = models.CharField(max_length=50, unique=True, blank=True, default="")
    amount = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    donation_type = models.CharField(
        max_length=20,
        choices=DonationType.choices,
        default=DonationType.MONEY,
    )
    estimated_value = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    description = models.CharField(max_length=255, blank=True)
    payment_method = models.CharField(
        max_length=20,
        choices=PaymentMethod.choices,
        blank=True,
        default="",
    )
    portion_count = models.PositiveIntegerField(null=True, blank=True)
    transfer_date = models.DateField()
    activity = models.ForeignKey(
        "activities.Activity",
        null=True,
        blank=True,
        related_name="donation_confirmations",
        on_delete=models.PROTECT,
    )
    proof = models.ImageField(
        upload_to="confirmations/",
        null=True,
        blank=True,
        validators=[validate_image_size],
    )
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    rejection_reason = models.CharField(max_length=255, blank=True)
    verified_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
    )
    reviewed_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-created_at"]
