from .settings import *  # noqa: F403

SECRET_KEY = "test-only-secret-key-that-is-long-enough-for-jwt"
DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.sqlite3",
        "NAME": BASE_DIR / "db_test.sqlite3",
    }
}
