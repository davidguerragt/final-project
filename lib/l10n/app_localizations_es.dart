// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Final Project';

  @override
  String get signInTitle => 'Bienvenido';

  @override
  String get signInSubtitle => 'Inicia sesión para continuar';

  @override
  String get signUpTitle => 'Crear cuenta';

  @override
  String get signUpSubtitle => 'Regístrate con tu correo electrónico';

  @override
  String get email => 'Correo electrónico';

  @override
  String get password => 'Contraseña';

  @override
  String get confirmPassword => 'Confirmar contraseña';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get sendResetLink => 'Enviar enlace de recuperación';

  @override
  String get backToSignIn => 'Volver al inicio de sesión';

  @override
  String get resetPasswordSubtitle =>
      'Te enviaremos un enlace para restablecerla';

  @override
  String get resetEmailSent =>
      'Si el correo está registrado, recibirás un enlace para restablecer la contraseña.';

  @override
  String get welcome => 'Sesión iniciada';

  @override
  String get loading => 'Cargando…';

  @override
  String get splashLoading => 'Iniciando Optio';

  @override
  String get splashError => 'No se pudo cargar la sesión.';

  @override
  String get retry => 'Reintentar';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get invalidEmail => 'Ingresa un correo electrónico válido.';

  @override
  String get requiredField => 'Este campo es obligatorio.';

  @override
  String get passwordRequirements =>
      'Usa al menos 8 caracteres, una letra y un número.';

  @override
  String get passwordsDoNotMatch => 'Las contraseñas no coinciden.';

  @override
  String get firebaseNotConfigured =>
      'Firebase no está configurado. Consulta README.md para configurarlo.';

  @override
  String get emailAlreadyInUse =>
      'Ya existe una cuenta con ese correo electrónico.';

  @override
  String get weakPassword =>
      'La contraseña no cumple los requisitos de seguridad.';

  @override
  String get wrongCredentials => 'El correo o la contraseña no son correctos.';

  @override
  String get tooManyRequests =>
      'Demasiados intentos. Espera un momento y vuelve a intentarlo.';

  @override
  String get networkError =>
      'No se pudo conectar. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get genericAuthError =>
      'No se pudo completar la solicitud. Inténtalo de nuevo.';
}
