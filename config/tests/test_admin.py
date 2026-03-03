"""Tests for the Django admin interface."""
from django.test import TestCase, Client
from django.contrib.auth import get_user_model
from django.urls import reverse

class AdminTestCase(TestCase):
    """Test the admin interface."""
    def setUp(self):
        """Set up the test case."""
        self.client = Client()
        self.admin_user = get_user_model().objects.create_superuser(
            email='admin@example.com',
            password='adminpassword'
        )
        self.client.force_login(self.admin_user)