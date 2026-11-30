from django.db import models
from apps.activities.models import Activity
from common.validators import validate_image_size

class Expense(models.Model):
    class Status(models.TextChoices):
        ACTIVE = "ACTIVE", "Aktif"
        CANCELLED = "CANCELLED", "Dibatalkan"

    description = models.CharField(max_length=255)
    category = models.CharField(max_length=100)
    activity = models.ForeignKey(Activity, null=True, blank=True, on_delete=models.PROTECT)
    amount = models.DecimalField(max_digits=14, decimal_places=2)
    proof = models.ImageField(
        upload_to="receipts/",
        null=True,
        blank=True,
        validators=[validate_image_size],
    )
    spent_at = models.DateField()
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.ACTIVE)
    cancellation_reason = models.CharField(max_length=255, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["-spent_at", "-created_at"]
