from django.core.exceptions import ValidationError


def validate_image_size(image):
    if image.size > 5 * 1024 * 1024:
        raise ValidationError("Ukuran gambar maksimal 5 MB.", code="image_too_large")
