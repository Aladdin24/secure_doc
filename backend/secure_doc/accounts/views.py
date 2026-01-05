# accounts/views.py
from documents.permissions import IsAdminUser
from django.utils import timezone
from .models import InvitationToken, User
from django.core.mail import send_mail
from django.conf import settings
from datetime import timedelta
from rest_framework.decorators import permission_classes
from django.shortcuts import render, redirect
from django.utils import timezone
from accounts.models import InvitationToken, User


#------------------------------ Account Activation View -----------------------------------
def activate_account_page(request):
    token = request.GET.get('token') or request.POST.get('token')
    if not token:
        return render(request, 'activation/activation_error.html', {
            'error': 'Token manquant'
        })

    try:
        invite = InvitationToken.objects.get(token=token)
        if not invite.is_valid():
            return render(request, 'activation/activation_error.html', {
                'error': 'Ce lien a expiré ou a déjà été utilisé.'
            })
    except InvitationToken.DoesNotExist:
        return render(request, 'activation/activation_error.html', {
            'error': 'Lien d’activation invalide.'
        })

    if request.method == 'GET':
        return render(request, 'activation/activate_account.html', {
            'token': token,
            'email': invite.invited_email
        })

    # POST
    password = request.POST.get('password')
    public_key = request.POST.get('public_key')

    if not password or not public_key:
        return render(request, 'activation/activate_account.html', {
            'token': token,
            'email': invite.invited_email,
            'error': 'Tous les champs sont obligatoires'
        })

    # Validation mot de passe
    from django.contrib.auth.password_validation import validate_password
    from django.core.exceptions import ValidationError
    try:
        validate_password(password, user=User(email=invite.invited_email))
    except ValidationError as e:
        return render(request, 'activation/activate_account.html', {
            'token': token,
            'email': invite.invited_email,
            'error': ' '.join(e.messages)
        })

    try:
        user = User.objects.create_user(
            email=invite.invited_email,
            password=password,
            public_key=public_key,
            is_active=True,
            created_by=invite.created_by
        )
        invite.used = True
        invite.save()
    except Exception:
        return render(request, 'activation/activate_account.html', {
            'token': token,
            'email': invite.invited_email,
            'error': 'Erreur serveur. Veuillez réessayer.'
        })

    return render(request, 'activation/activation_success.html')
    

#------------------------------ Admin Dashboard Views -----------------------------------

from django.shortcuts import get_object_or_404, render, redirect
from django.contrib import messages
from .models import User, InvitationToken
from documents.models import Category, Document
from .forms import InviteUserForm
from django.core.mail import EmailMultiAlternatives
from django.template.loader import render_to_string

@permission_classes([IsAdminUser])
def admin_dashboard(request):
    user_count = User.objects.count()
    active_user_count = User.objects.filter(is_active=True).count()
    doc_count = Document.objects.count()
    category_count = Category.objects.count()
    return render(request, 'admin_dashboard/dashboard.html', {
        'user_count': user_count,
        'active_user_count': active_user_count,
        'doc_count': doc_count,
        'category_count': category_count,
    })

@permission_classes([IsAdminUser])
def admin_users(request):
    users = User.objects.all().order_by('-date_joined')
    return render(request, 'admin_dashboard/users.html', {'users': users})

@permission_classes([IsAdminUser])
def admin_invite_user(request):
    if request.method == 'POST':
        form = InviteUserForm(request.POST)
        if form.is_valid():
            email = form.cleaned_data['email']
            # Créer le token
            invite = InvitationToken.objects.create(
                invited_email=email,
                created_by=request.user,
                expires_at=timezone.now() + timedelta(hours=72)
            )

        # Envoyer email (à configurer avec SendGrid/SMTP en prod)
        activation_link = request.build_absolute_uri(
            f"/accounts/activate/?token={invite.token}"
        )
        send_mail(
            subject="Invitation à SecureDoc",
            message=f"Bonjour,\n\nCliquez ici pour activer votre compte : {activation_link}",
            from_email=settings.DEFAULT_FROM_EMAIL,
            recipient_list=[email],
        )
        messages.success(request, f"Invitation envoyée à {email}")
        return redirect('admin_users')
    else:
        form = InviteUserForm()
    return render(request, 'admin_dashboard/invite_user.html', {'form': form})



@permission_classes([IsAdminUser])
def admin_toggle_user_active(request, user_id):
    user = get_object_or_404(User, id=user_id)
    if user == request.user:
        messages.error(request, "Vous ne pouvez pas désactiver votre propre compte.")
        return redirect('admin_users')
    
    user.is_active = not user.is_active
    user.save()
    status = "activé" if user.is_active else "désactivé"
    messages.success(request, f"L'utilisateur {user.email} a été {status}.")
    return redirect('admin_users')