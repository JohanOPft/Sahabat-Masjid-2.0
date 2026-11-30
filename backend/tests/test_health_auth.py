from django.contrib.auth import get_user_model
from django.urls import reverse
from rest_framework.test import APITestCase


class HealthAndAuthTests(APITestCase):
    def test_health_endpoint(self):
        response = self.client.get("/api/health/")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["status"], "ok")

    def test_jwt_login(self):
        user = get_user_model().objects.create_user(
            username="takmir",
            email="takmir@alikhlas.id",
            password="takmir123",
            role="TAKMIR",
        )
        response = self.client.post(
            reverse("token"),
            {"username": user.username, "password": "takmir123"},
            format="json",
        )
        self.assertEqual(response.status_code, 200)
        self.assertIn("access", response.json())

    def test_logout_blacklists_refresh_token(self):
        user = get_user_model().objects.create_user(
            username="logout-test",
            password="secret-pass-123",
            role="MARBOT",
        )
        tokens = self.client.post(
            reverse("token"),
            {"username": user.username, "password": "secret-pass-123"},
            format="json",
        ).json()
        self.client.credentials(
            HTTP_AUTHORIZATION=f"Bearer {tokens['access']}",
        )
        response = self.client.post(
            "/api/v1/auth/logout/",
            {"refresh": tokens["refresh"]},
            format="json",
        )
        self.assertEqual(response.status_code, 205)
        self.assertEqual(
            self.client.post(
                reverse("token-refresh"),
                {"refresh": tokens["refresh"]},
                format="json",
            ).status_code,
            401,
        )
