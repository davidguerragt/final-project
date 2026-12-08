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

  @override
  String get homeTitle => 'Resumen financiero';

  @override
  String get homeNav => 'Inicio';

  @override
  String get totalBalance => 'Saldo total';

  @override
  String get recentTransactions => 'Transacciones recientes';

  @override
  String get budgetAlerts => 'Alertas de presupuestos';

  @override
  String get noRecentTransactions => 'Aún no tienes transacciones.';

  @override
  String get noBudgetAlerts => 'No hay presupuestos próximos al límite.';

  @override
  String get accounts => 'Cuentas';

  @override
  String get transactions => 'Transacciones';

  @override
  String get categories => 'Categorías';

  @override
  String get account => 'Cuenta';

  @override
  String get category => 'Categoría';

  @override
  String get budgets => 'Presupuestos';

  @override
  String get addAccount => 'Crear cuenta';

  @override
  String get addTransaction => 'Crear transacción';

  @override
  String get addCategory => 'Crear categoría';

  @override
  String get addBudget => 'Crear presupuesto';

  @override
  String get editAccount => 'Editar cuenta';

  @override
  String get editTransaction => 'Editar transacción';

  @override
  String get editCategory => 'Editar categoría';

  @override
  String get editBudget => 'Editar presupuesto';

  @override
  String get accountName => 'Nombre de la cuenta';

  @override
  String get accountType => 'Tipo de cuenta';

  @override
  String get cashAccount => 'Efectivo';

  @override
  String get bankAccount => 'Bancaria';

  @override
  String get bankName => 'Banco';

  @override
  String get openingBalance => 'Saldo inicial';

  @override
  String get categoryName => 'Nombre de la categoría';

  @override
  String get description => 'Descripción';

  @override
  String get amount => 'Monto';

  @override
  String get budgetLimit => 'Límite';

  @override
  String get period => 'Período';

  @override
  String get weekly => 'Semanal';

  @override
  String get monthly => 'Mensual';

  @override
  String get yearly => 'Anual';

  @override
  String get spent => 'Gastado';

  @override
  String get remaining => 'Restante';

  @override
  String get overBudget => 'Presupuesto excedido';

  @override
  String get nearBudgetLimit => 'Cerca del límite del presupuesto';

  @override
  String get income => 'Ingreso';

  @override
  String get expense => 'Gasto';

  @override
  String get transactionDate => 'Fecha';

  @override
  String get transactionType => 'Tipo de transacción';

  @override
  String get chooseAccount => 'Selecciona una cuenta';

  @override
  String get chooseCategory => 'Selecciona una categoría';

  @override
  String get chooseBank => 'Selecciona un banco';

  @override
  String get filterAccount => 'Filtrar por cuenta';

  @override
  String get filterCategory => 'Filtrar por categoría';

  @override
  String get allAccounts => 'Todas las cuentas';

  @override
  String get allCategories => 'Todas las categorías';

  @override
  String get dateRange => 'Rango de fechas';

  @override
  String get clearFilters => 'Limpiar filtros';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get edit => 'Editar';

  @override
  String get delete => 'Eliminar';

  @override
  String get confirmDeleteTitle => 'Confirmar eliminación';

  @override
  String get confirmDeleteMessage =>
      '¿Seguro que deseas eliminar este elemento?';

  @override
  String get emptyAccounts => 'Aún no tienes cuentas.';

  @override
  String get emptyCategories => 'Aún no tienes categorías.';

  @override
  String get emptyBudgets => 'Aún no tienes presupuestos.';

  @override
  String get emptyFilteredTransactions =>
      'No hay transacciones con esos filtros.';

  @override
  String get accountInUse =>
      'No puedes eliminar una cuenta que tiene transacciones.';

  @override
  String get categoryInUse =>
      'No puedes eliminar una categoría que está en uso.';

  @override
  String get budgetInUse =>
      'No puedes eliminar este presupuesto mientras tenga transacciones asociadas.';

  @override
  String get duplicateCategory => 'Ya existe una categoría con ese nombre.';

  @override
  String get duplicateBudget =>
      'Ya existe un presupuesto para esa categoría y período.';

  @override
  String get invalidAccount => 'Revisa los datos de la cuenta.';

  @override
  String get invalidCategory => 'Ingresa un nombre de categoría.';

  @override
  String get invalidTransaction => 'Revisa los datos de la transacción.';

  @override
  String get transactionReferencesUnavailable =>
      'La cuenta o categoría seleccionada ya no está disponible. Actualiza la pantalla y vuelve a elegirla.';

  @override
  String get invalidBudget => 'Revisa los datos del presupuesto.';

  @override
  String get financeStorageError =>
      'No se pudieron guardar los datos financieros de forma segura.';

  @override
  String get financeDataError =>
      'Los datos guardados no se pudieron leer. No se modificaron.';

  @override
  String get financeBackendUnavailable =>
      'El servicio financiero no está disponible. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get financeAuthenticationRequired =>
      'Inicia sesión otra vez para acceder a tus registros financieros en la nube.';

  @override
  String get financeSyncPending =>
      'Hay registros financieros locales pendientes de subir antes de continuar en modo solo nube.';

  @override
  String get financeSyncRejected =>
      'El servicio financiero rechazó el cambio. Revísalo e inténtalo de nuevo.';

  @override
  String get amountMustBePositive => 'Ingresa un monto mayor que cero.';

  @override
  String get balanceMustBeNonNegative =>
      'El saldo inicial no puede ser negativo.';

  @override
  String get nameRequired => 'El nombre es obligatorio.';

  @override
  String get selectAccount => 'Selecciona una cuenta.';

  @override
  String get selectCategory => 'Selecciona una categoría.';

  @override
  String get bankRequired => 'Selecciona un banco para la cuenta bancaria.';

  @override
  String get noAccountsForTransaction =>
      'Crea una cuenta antes de registrar transacciones.';

  @override
  String get noCategoriesForTransaction =>
      'Crea una categoría antes de registrar transacciones.';

  @override
  String budgetProgress(Object spent, Object limit) {
    return '$spent de $limit';
  }

  @override
  String get transactionDescriptionHint => 'Nota (opcional)';

  @override
  String get noBudgetForCategory => 'Sin presupuesto';

  @override
  String get balance => 'Saldo';

  @override
  String get startDate => 'Desde';

  @override
  String get endDate => 'Hasta';

  @override
  String selectedDateRange(Object start, Object end) {
    return '$start – $end';
  }

  @override
  String get profile => 'Perfil';

  @override
  String get name => 'Nombre';

  @override
  String get nameNotSet => 'Sin nombre';

  @override
  String get language => 'Idioma';

  @override
  String get spanish => 'Español';

  @override
  String get english => 'Inglés';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get changePassword => 'Cambiar contraseña';

  @override
  String get currentPassword => 'Contraseña actual';

  @override
  String get newPassword => 'Nueva contraseña';

  @override
  String get confirmNewPassword => 'Confirmar nueva contraseña';

  @override
  String get currentPasswordRequired => 'Ingresa tu contraseña actual.';

  @override
  String get reauthenticationRequired =>
      'Vuelve a iniciar sesión para completar esta acción.';

  @override
  String get profileUpdated => 'El perfil se actualizó correctamente.';

  @override
  String get emailVerificationSent =>
      'El nombre se actualizó. Confirma el cambio de correo desde el enlace enviado a la nueva dirección.';

  @override
  String get passwordChanged => 'La contraseña se cambió correctamente.';

  @override
  String get profileLoadError => 'No se pudo cargar el perfil.';

  @override
  String get languageSaveError => 'No se pudo guardar el idioma seleccionado.';
}
