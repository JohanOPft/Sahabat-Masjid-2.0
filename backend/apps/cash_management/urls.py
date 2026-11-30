from django.urls import path

from .views import CashAccountView, CashMovementListView

urlpatterns = [
    path("", CashAccountView.as_view(), name="cash-account"),
    path("movements/", CashMovementListView.as_view(), name="cash-movements"),
]
