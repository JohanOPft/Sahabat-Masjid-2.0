from django.db import models

class Donation(models.Model):
    class Type(models.TextChoices):
        MONEY = "MONEY", "Uang"
        GOODS = "GOODS", "Barang"
        SERVICE = "SERVICE", "Jasa"
        FOOD = "FOOD", "Makanan"

    class Status(models.TextChoices):
        ACTIVE = "ACTIVE", "Aktif"
        CANCELLED = "CANCELLED", "Dibatalkan"

    donor_name = models.CharField(max_length=150, blank=True, default="")
    is_anonymous = models.BooleanField(default=False)
    donation_type = models.CharField(max_length=20, choices=Type.choices)
    amount = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    estimated_value = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    description = models.CharField(max_length=255, blank=True)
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
