from django.db import models


class Donation(models.Model):
    class Type(models.TextChoices):
        MONEY = "MONEY", "Uang"
        GOODS = "GOODS", "Barang"
        SERVICE = "SERVICE", "Jasa"
        FOOD = "FOOD", "Makanan"

    class Status(models.TextChoices):
        ACTIVE = "ACTIVE", "Terverifikasi"
        CANCELLED = "CANCELLED", "Dibatalkan"

    class PaymentMethod(models.TextChoices):
        CASH = "CASH", "Tunai"
        TRANSFER = "TRANSFER", "Transfer"
        QRIS = "QRIS", "QRIS"

    donor_name = models.CharField(max_length=150, blank=True, default="")
    is_anonymous = models.BooleanField(default=False)
    donation_type = models.CharField(max_length=20, choices=Type.choices)
    amount = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    estimated_value = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    description = models.CharField(max_length=255, blank=True)
    payment_method = models.CharField(
        max_length=20,
        choices=PaymentMethod.choices,
        blank=True,
        default="",
    )
    portion_count = models.PositiveIntegerField(null=True, blank=True)
    activity = models.ForeignKey(
        "activities.Activity",
        null=True,
        blank=True,
        related_name="donations",
        on_delete=models.PROTECT,
    )
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.ACTIVE)
    cancellation_reason = models.CharField(max_length=255, blank=True)
    donated_at = models.DateField()
    confirmation = models.OneToOneField(
        "confirmations.DonationConfirmation",
        null=True,
        blank=True,
        related_name="verified_donation",
        on_delete=models.PROTECT,
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["-donated_at", "-created_at"]
