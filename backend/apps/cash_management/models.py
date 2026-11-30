from django.conf import settings
from django.db import models


class CashAccount(models.Model):
    code = models.CharField(max_length=30, unique=True, default="main")
    name = models.CharField(max_length=100, default="Kas Utama")
    balance = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    updated_at = models.DateTimeField(auto_now=True)


class CashMovement(models.Model):
    class Direction(models.TextChoices):
        IN = "IN", "Masuk"
        OUT = "OUT", "Keluar"

    account = models.ForeignKey(CashAccount, on_delete=models.PROTECT)
    direction = models.CharField(max_length=3, choices=Direction.choices)
    amount = models.DecimalField(max_digits=14, decimal_places=2)
    source = models.CharField(max_length=40)
    source_id = models.CharField(max_length=50)
    idempotency_key = models.CharField(max_length=100, unique=True)
    description = models.CharField(max_length=255)
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-created_at", "-pk"]
        indexes = [models.Index(fields=["source", "source_id"])]
