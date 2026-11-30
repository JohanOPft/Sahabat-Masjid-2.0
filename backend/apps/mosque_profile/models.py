from django.db import models
from common.validators import validate_image_size

class MosqueProfile(models.Model):
    name = models.CharField(max_length=200, default="Masjid Al-Ikhlas")
    address = models.TextField(blank=True)
    phone = models.CharField(max_length=30, blank=True)
    bank_name = models.CharField(max_length=100, blank=True)
    account_number = models.CharField(max_length=50, blank=True)
    account_holder = models.CharField(max_length=150, blank=True)
    qris_image = models.ImageField(
        upload_to="mosque/",
        null=True,
        blank=True,
        validators=[validate_image_size],
    )
    description = models.TextField(blank=True)
    updated_at = models.DateTimeField(auto_now=True)
