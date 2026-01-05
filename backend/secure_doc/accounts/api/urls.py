# accounts/api/urls.py
from django.urls import path
from .views import  RegisterPublicKeyView, profile_view, update_profile_view, change_password_view


urlpatterns = [
   

    # API Endpoints (JSON)
    path('profile/', profile_view, name='profile'),
    path('profile/update/', update_profile_view, name='update_profile'),
    path('password/change/', change_password_view, name='change_password'),
    path('users/public-key/', RegisterPublicKeyView.as_view()),
    
]