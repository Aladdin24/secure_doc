# accounts/forms.py

from django import forms
from django.core.validators import validate_email
from .models import User

class InviteUserForm(forms.Form):
    email = forms.EmailField(
        label="Email de l'utilisateur",
        widget=forms.EmailInput(attrs={'class': 'w-full px-3 py-2 border rounded'})
    )

    def clean_email(self):
        email = self.cleaned_data['email']
        if User.objects.filter(email=email).exists():
            raise forms.ValidationError("Cet utilisateur existe déjà.")
        return email