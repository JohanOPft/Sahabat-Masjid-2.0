from django.contrib.auth import get_user_model
from django.core.management.base import BaseCommand
from apps.mosque_profile.models import MosqueProfile


class Command(BaseCommand):
    help = "Create idempotent demo accounts and the initial mosque profile."

    def handle(self, *args, **options):
        User = get_user_model()
        accounts = [
            ("takmir", "takmir@alikhlas.id", "takmir123", "TAKMIR", "Bapak Abdul"),
            ("marbot", "marbot@alikhlas.id", "marbot123", "MARBOT", "Mas Risqon"),
        ]
        for username, email, password, role, full_name in accounts:
            user, created = User.objects.get_or_create(
                username=username,
                defaults={
                    "email": email,
                    "role": role,
                    "full_name": full_name,
                },
            )
            if created:
                user.set_password(password)
                user.save(update_fields=["password"])
                self.stdout.write(self.style.SUCCESS(f"Created {username}"))

        MosqueProfile.objects.get_or_create(
            name="Masjid Al-Ikhlas",
            defaults={
                "address": "Alamat Masjid Al-Ikhlas",
                "description": "Masjid Al-Ikhlas",
            },
        )
        self.stdout.write(self.style.SUCCESS("Seed data is ready"))
