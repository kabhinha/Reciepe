from django.test import TestCase
from django.contrib.auth import get_user_model

class UserModelTest(TestCase):
    def test_user_creation_with_email(self):
        email = 'test@example.com'
        password = 'testpass'
        self.user = get_user_model().objects.create_user(email=email, password=password)
        self.assertEqual(self.user.email, 'test@example.com')
        self.assertTrue(self.user.check_password('testpass'))
    
    def test_email_normalization(self):
        sample_emails = [ 
            ['test@example.com', 'test@example.com'],
            ['Test@example.com', 'Test@example.com'],
            ['TEST@EXAMPLE.com', 'TEST@example.com'],
            ['TeSt@ExAmPlE.Com', 'TeSt@example.com']
        ]
        for email, expected in sample_emails:
            user = get_user_model().objects.create_user(email=email, password='test123')
            self.assertEqual(user.email, expected)
    
    def test_superuser_creation(self):
        user = get_user_model().objects.create_superuser(
            email='admin@example.com',
            password='adminpass'
        )
        self.assertTrue(user.is_superuser)
        self.assertTrue(user.is_staff)
    
    def test_user_without_email_raises_error(self):
        with self.assertRaises(ValueError):
            get_user_model().objects.create_user(email=None, password='test123')