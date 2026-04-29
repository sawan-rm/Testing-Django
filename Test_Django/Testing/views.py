from django.shortcuts import render
from .models import chaiVarity

# Create your views here.
def all_testing(request):
    chais = chaiVarity.objects
    return render(request, 'Testing/all_Testing.html')