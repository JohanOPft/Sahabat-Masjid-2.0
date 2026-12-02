from django.urls import path

from .views import CashAccountView, CashMovementListView, PublicCashSummaryView

urlpatterns = [
    path("public/", PublicCashSummaryView.as_view(), name="cash-public-summary"),
    path("", CashAccountView.as_view(), name="cash-account"),
    path("movements/", CashMovementListView.as_view(), name="cash-movements"),
]
