# documents/views.py
from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from django.shortcuts import get_object_or_404
from .models import Category
from .permissions import IsAdminUser


#----------------------------------------Category Management (Admin)--------------------------
@api_view(['GET'])
@permission_classes([IsAdminUser])
def list_categories(request):
    categories = Category.objects.all().order_by('name')
    data = [
        {
            'id': str(cat.id),
            'name': cat.name,
            'description': cat.description,
            # 'created_at': cat.created_at
        }
        for cat in categories
    ]
    return Response(data)

@api_view(['POST'])
@permission_classes([IsAdminUser])
def create_category(request):
    name = request.data.get('name')
    description = request.data.get('description', '')

    if not name:
        return Response({'error': 'Le nom est requis'}, status=status.HTTP_400_BAD_REQUEST)

    if Category.objects.filter(name__iexact=name).exists():
        return Response({'error': 'Cette catégorie existe déjà'}, status=status.HTTP_400_BAD_REQUEST)

    category = Category.objects.create(name=name.strip(), description=description.strip())
    return Response({
        'id': str(category.id),
        'name': category.name,
        'description': category.description
    }, status=status.HTTP_201_CREATED)

@api_view(['PUT'])
@permission_classes([IsAdminUser])
def update_category(request, category_id):
    category = get_object_or_404(Category, id=category_id)

    name = request.data.get('name', category.name)
    description = request.data.get('description', category.description)

    # Vérifier unicité si changement de nom
    if name != category.name and Category.objects.filter(name__iexact=name).exists():
        return Response({'error': 'Ce nom de catégorie est déjà utilisé'}, status=status.HTTP_400_BAD_REQUEST)

    category.name = name.strip()
    category.description = description.strip()
    category.save()

    return Response({
        'id': str(category.id),
        'name': category.name,
        'description': category.description
    })

@api_view(['DELETE'])
@permission_classes([IsAdminUser])
def delete_category(request, category_id):
    category = get_object_or_404(Category, id=category_id)

    # Optionnel : empêcher la suppression si des documents y sont liés
    if category.document_set.exists():
        return Response(
            {'error': 'Impossible de supprimer une catégorie contenant des documents'},
            status=status.HTTP_400_BAD_REQUEST
        )

    category.delete()
    return Response({'message': 'Catégorie supprimée'}, status=status.HTTP_204_NO_CONTENT)