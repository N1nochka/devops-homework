from django.http import JsonResponse
from django.urls import path


def health(request):
    return JsonResponse({"status": "ok", "service": "django-app"})


urlpatterns = [
    path("health/", health),
    path("", health),
]
