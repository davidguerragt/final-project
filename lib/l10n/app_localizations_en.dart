// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Final Project';

  @override
  String get signInTitle => 'Welcome';

  @override
  String get signInSubtitle => 'Sign in to continue';

  @override
  String get signUpTitle => 'Create an account';

  @override
  String get signUpSubtitle => 'Register with your email address';

  @override
  String get email => 'Email address';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get forgotPassword => 'Forgot your password?';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get resetPasswordSubtitle => 'We will email you a link to reset it';

  @override
  String get resetEmailSent =>
      'If the email is registered, you will receive a password reset link.';

  @override
  String get welcome => 'You are signed in';

  @override
  String get loading => 'Loading…';

  @override
  String get splashLoading => 'Starting Optio';

  @override
  String get splashError => 'The session could not be loaded.';

  @override
  String get retry => 'Retry';

  @override
  String get signOut => 'Sign out';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get requiredField => 'This field is required.';

  @override
  String get passwordRequirements =>
      'Use at least 8 characters, including a letter and a number.';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match.';

  @override
  String get firebaseNotConfigured =>
      'Firebase is not configured. See README.md for setup instructions.';

  @override
  String get emailAlreadyInUse => 'An account with this email already exists.';

  @override
  String get weakPassword =>
      'The password does not meet the security requirements.';

  @override
  String get wrongCredentials => 'The email or password is incorrect.';

  @override
  String get tooManyRequests =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get networkError =>
      'Could not connect. Check your connection and try again.';

  @override
  String get genericAuthError =>
      'The request could not be completed. Please try again.';
}
