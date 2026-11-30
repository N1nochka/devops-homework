from django.contrib import admin
from django.http import HttpResponse
from django.urls import path


def health(request):
    return HttpResponse("OK")


urlpatterns = [
    path("", health, name="health"),
    path("admin/", admin.site.urls),
]
