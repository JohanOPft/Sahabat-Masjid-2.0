from rest_framework.permissions import BasePermission


class MosqueStaffOnly(BasePermission):
    def has_permission(self, request, view):
        return bool(
            request.user
            and request.user.is_authenticated
            and request.user.role in {"TAKMIR", "MARBOT"}
        )


class TakmirOnly(BasePermission):
    def has_permission(self, request, view):
        return bool(
            request.user
            and request.user.is_authenticated
            and request.user.role == "TAKMIR"
        )
