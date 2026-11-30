from decimal import Decimal

from django.db import transaction

from .models import CashAccount, CashMovement


@transaction.atomic
def record_movement(
    *,
    direction,
    amount,
    source,
    source_id,
    description,
    actor=None,
    idempotency_key=None,
):
    value = Decimal(amount)
    if value <= 0:
        raise ValueError("Nilai mutasi kas harus lebih dari nol.")

    account, _ = CashAccount.objects.get_or_create(
        code="main",
        defaults={"name": "Kas Utama"},
    )
    account = CashAccount.objects.select_for_update().get(pk=account.pk)
    key = idempotency_key or f"{source}:{source_id}"
    movement, created = CashMovement.objects.get_or_create(
        idempotency_key=key,
        defaults={
            "account": account,
            "direction": direction,
            "amount": value,
            "source": source,
            "source_id": str(source_id),
            "description": description,
            "created_by": actor,
        },
    )
    if not created:
        return movement

    delta = value if direction == CashMovement.Direction.IN else -value
    if account.balance + delta < 0:
        raise ValueError("Saldo kas tidak mencukupi untuk pengeluaran ini.")
    account.balance += delta
    account.save(update_fields=["balance", "updated_at"])
    return movement
