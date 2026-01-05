from django.contrib import admin
from django.urls import path, include
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView
from django.views.generic import RedirectView
from drf_spectacular.views import SpectacularAPIView, SpectacularSwaggerView

urlpatterns = [
    #path('admin/', admin.site.urls),
    #path('admin/', RedirectView.as_view(url='/accounts/admin/dashboard/')),

    # Web Endpoints
    path('accounts/', include('accounts.urls')),
    path('documents/', include('documents.urls')),

    # API Endpoints
    path('api/accounts/', include('accounts.api.urls')),
    path('api/documents/', include('documents.api.urls')),
    
    
    # JWT
    path('api/token/', TokenObtainPairView.as_view(), name='token_obtain_pair'),
    path('api/token/refresh/', TokenRefreshView.as_view(), name='token_refresh'),


    # Swagger
    path('api/schema/', SpectacularAPIView.as_view(), name='schema'),
    path('api/docs/', SpectacularSwaggerView.as_view(url_name='schema'), name='swagger-ui'),
]