from django.shortcuts import render
from django.urls import path

def chat_view(request):
    return render(request, "chat.html")

urlpatterns = [
    path("chat/", chat_view),
]