# documents/urls.py
from django.urls import path
from . import views

urlpatterns = [
    
    # Gestion des catégories (admin only)
    path('categories/', views.list_categories, name='list_categories'),
    path('categories/create/', views.create_category, name='create_category'),
    path('categories/update/<uuid:category_id>/', views.update_category, name='update_category'),
    path('categories/delete/<uuid:category_id>/', views.delete_category, name='delete_category'),
    
]