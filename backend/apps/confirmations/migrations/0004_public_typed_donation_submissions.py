import django.db.models.deletion
from django.db import migrations, models


class Migration(migrations.Migration):
    dependencies = [
        ("activities", "0001_initial"),
        ("confirmations", "0003_alter_donationconfirmation_proof"),
    ]

    operations = [
        migrations.AlterField(
            model_name="donationconfirmation",
            name="sender_name",
            field=models.CharField(blank=True, default="", max_length=150),
        ),
        migrations.AlterField(
            model_name="donationconfirmation",
            name="reference_code",
            field=models.CharField(blank=True, default="", max_length=50, unique=True),
        ),
        migrations.AlterField(
            model_name="donationconfirmation",
            name="amount",
            field=models.DecimalField(decimal_places=2, default=0, max_digits=14),
        ),
        migrations.AddField(
            model_name="donationconfirmation",
            name="donation_type",
            field=models.CharField(
                choices=[
                    ("MONEY", "Uang"),
                    ("GOODS", "Barang"),
                    ("SERVICE", "Jasa"),
                    ("FOOD", "Makanan"),
                ],
                default="MONEY",
                max_length=20,
            ),
        ),
        migrations.AddField(
            model_name="donationconfirmation",
            name="estimated_value",
            field=models.DecimalField(decimal_places=2, default=0, max_digits=14),
        ),
        migrations.AddField(
            model_name="donationconfirmation",
            name="description",
            field=models.CharField(blank=True, default="", max_length=255),
        ),
        migrations.AddField(
            model_name="donationconfirmation",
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
            model_name="donationconfirmation",
            name="portion_count",
            field=models.PositiveIntegerField(blank=True, null=True),
        ),
        migrations.AddField(
            model_name="donationconfirmation",
            name="activity",
            field=models.ForeignKey(
                blank=True,
                null=True,
                on_delete=django.db.models.deletion.PROTECT,
                related_name="donation_confirmations",
                to="activities.activity",
            ),
        ),
    ]
