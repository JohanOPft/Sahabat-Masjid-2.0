import django.db.models.deletion
from django.db import migrations, models


class Migration(migrations.Migration):
    dependencies = [
        ("activities", "0001_initial"),
        ("donations", "0003_donation_confirmation"),
    ]

    operations = [
        migrations.AlterField(
            model_name="donation",
            name="status",
            field=models.CharField(
                choices=[
                    ("ACTIVE", "Terverifikasi"),
                    ("CANCELLED", "Dibatalkan"),
                ],
                default="ACTIVE",
                max_length=20,
            ),
        ),
        migrations.AddField(
            model_name="donation",
            name="activity",
            field=models.ForeignKey(
                blank=True,
                null=True,
                on_delete=django.db.models.deletion.PROTECT,
                related_name="donations",
                to="activities.activity",
            ),
        ),
        migrations.AddField(
            model_name="donation",
            name="payment_method",
            field=models.CharField(
                blank=True,
                choices=[
                    ("CASH", "Tunai"),
                    ("TRANSFER", "Transfer"),
                    ("QRIS", "QRIS"),
                ],
                default="",
                max_length=20,
            ),
        ),
        migrations.AddField(
            model_name="donation",
            name="portion_count",
            field=models.PositiveIntegerField(blank=True, null=True),
        ),
    ]
