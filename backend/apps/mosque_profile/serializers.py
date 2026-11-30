from rest_framework import serializers
from .models import MosqueProfile

class MosqueProfileSerializer(serializers.ModelSerializer):
    class Meta:
        model = MosqueProfile
        fields = "__all__"
