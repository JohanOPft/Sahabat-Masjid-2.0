from django.contrib import admin
from django.http import JsonResponse
from django.urls import include, path
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.status import HTTP_205_RESET_CONTENT
from rest_framework.views import APIView
from rest_framework_simplejwt.serializers import TokenBlacklistSerializer
from rest_framework_simplejwt.views import TokenRefreshView
from apps.accounts.token_views import CurrentUserView, LoginTokenView

def health(request):
    return JsonResponse({"status": "ok", "service": "sahabat-masjid-api"})


class LogoutView(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        serializer = TokenBlacklistSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return Response(status=HTTP_205_RESET_CONTENT)


urlpatterns = [
    path("admin/", admin.site.urls),
    path("api/health/", health),
    path("api/v1/auth/token/", LoginTokenView.as_view(), name="token"),
    path("api/v1/auth/token/refresh/", TokenRefreshView.as_view(), name="token-refresh"),
    path("api/v1/auth/me/", CurrentUserView.as_view(), name="current-user"),
    path("api/v1/auth/logout/", LogoutView.as_view(), name="logout"),
    path("api/v1/accounts/", include("apps.accounts.urls")),
    path("api/v1/activities/", include("apps.activities.urls")),
    path("api/v1/donations/", include("apps.donations.urls")),
    path("api/v1/expenses/", include("apps.expenses.urls")),
    path("api/v1/cash/", include("apps.cash_management.urls")),
    path("api/v1/donation-confirmations/", include("apps.confirmations.urls")),
    path("api/v1/reports/", include("apps.reports.urls")),
    path("api/v1/mosque-profile/", include("apps.mosque_profile.urls")),
    path("api/v1/audit/", include("apps.audit.urls")),
]
