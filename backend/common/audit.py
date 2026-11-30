from apps.audit.models import AuditLog


def record_audit(actor, action, instance, reason="", details=None):
    AuditLog.objects.create(
        actor=actor if getattr(actor, "is_authenticated", False) else None,
        action=action,
        object_type=instance._meta.label,
        object_id=str(instance.pk),
        reason=reason,
        details=details or {},
    )
