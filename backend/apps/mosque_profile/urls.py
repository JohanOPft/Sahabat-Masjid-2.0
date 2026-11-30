from rest_framework.routers import DefaultRouter
from .views import MosqueProfileViewSet
router = DefaultRouter()
router.register("", MosqueProfileViewSet)
urlpatterns = router.urls
