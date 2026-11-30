from rest_framework.routers import DefaultRouter
from .views import DonationConfirmationViewSet
router = DefaultRouter()
router.register("", DonationConfirmationViewSet, basename="confirmation")
urlpatterns = router.urls
