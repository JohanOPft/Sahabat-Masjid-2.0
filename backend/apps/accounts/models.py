from django.contrib.auth.models import AbstractUser
from django.db import models


class User(AbstractUser):
    class Role(models.TextChoices):
        TAKMIR = "TAKMIR", "Takmir"
        MARBOT = "MARBOT", "Admin/Marbot"

    role = models.CharField(max_length=20, choices=Role.choices, default=Role.MARBOT)
    full_name = models.CharField(max_length=150, blank=True)
    is_active = models.BooleanField(default=True)

    def save(self, *args, **kwargs):
        if self.full_name and not self.first_name:
            self.first_name = self.full_name
        super().save(*args, **kwargs)
