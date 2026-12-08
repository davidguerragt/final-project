import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('es'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Final Project'**
  String get appTitle;

  /// No description provided for @signInTitle.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para continuar'**
  String get signInSubtitle;

  /// No description provided for @signUpTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get signUpTitle;

  /// No description provided for @signUpSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Regístrate con tu correo electrónico'**
  String get signUpSubtitle;

  /// No description provided for @email.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get email;

  /// No description provided for @password.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get confirmPassword;

  /// No description provided for @signIn.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get createAccount;

  /// No description provided for @forgotPassword.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get forgotPassword;

  /// No description provided for @sendResetLink.
  ///
  /// In es, this message translates to:
  /// **'Enviar enlace de recuperación'**
  String get sendResetLink;

  /// No description provided for @backToSignIn.
  ///
  /// In es, this message translates to:
  /// **'Volver al inicio de sesión'**
  String get backToSignIn;

  /// No description provided for @resetPasswordSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Te enviaremos un enlace para restablecerla'**
  String get resetPasswordSubtitle;

  /// No description provided for @resetEmailSent.
  ///
  /// In es, this message translates to:
  /// **'Si el correo está registrado, recibirás un enlace para restablecer la contraseña.'**
  String get resetEmailSent;

  /// No description provided for @welcome.
  ///
  /// In es, this message translates to:
  /// **'Sesión iniciada'**
  String get welcome;

  /// No description provided for @loading.
  ///
  /// In es, this message translates to:
  /// **'Cargando…'**
  String get loading;

  /// No description provided for @splashLoading.
  ///
  /// In es, this message translates to:
  /// **'Iniciando Optio'**
  String get splashLoading;

  /// No description provided for @splashError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la sesión.'**
  String get splashError;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @signOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get signOut;

  /// No description provided for @invalidEmail.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un correo electrónico válido.'**
  String get invalidEmail;

  /// No description provided for @requiredField.
  ///
  /// In es, this message translates to:
  /// **'Este campo es obligatorio.'**
  String get requiredField;

  /// No description provided for @passwordRequirements.
  ///
  /// In es, this message translates to:
  /// **'Usa al menos 8 caracteres, una letra y un número.'**
  String get passwordRequirements;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden.'**
  String get passwordsDoNotMatch;

  /// No description provided for @firebaseNotConfigured.
  ///
  /// In es, this message translates to:
  /// **'Firebase no está configurado. Consulta README.md para configurarlo.'**
  String get firebaseNotConfigured;

  /// No description provided for @emailAlreadyInUse.
  ///
  /// In es, this message translates to:
  /// **'Ya existe una cuenta con ese correo electrónico.'**
  String get emailAlreadyInUse;

  /// No description provided for @weakPassword.
  ///
  /// In es, this message translates to:
  /// **'La contraseña no cumple los requisitos de seguridad.'**
  String get weakPassword;

  /// No description provided for @wrongCredentials.
  ///
  /// In es, this message translates to:
  /// **'El correo o la contraseña no son correctos.'**
  String get wrongCredentials;

  /// No description provided for @tooManyRequests.
  ///
  /// In es, this message translates to:
  /// **'Demasiados intentos. Espera un momento y vuelve a intentarlo.'**
  String get tooManyRequests;

  /// No description provided for @networkError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar. Comprueba tu conexión e inténtalo de nuevo.'**
  String get networkError;

  /// No description provided for @genericAuthError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la solicitud. Inténtalo de nuevo.'**
  String get genericAuthError;

  /// No description provided for @homeTitle.
  ///
  /// In es, this message translates to:
  /// **'Resumen financiero'**
  String get homeTitle;

  /// No description provided for @homeNav.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get homeNav;

  /// No description provided for @totalBalance.
  ///
  /// In es, this message translates to:
  /// **'Saldo total'**
  String get totalBalance;

  /// No description provided for @recentTransactions.
  ///
  /// In es, this message translates to:
  /// **'Transacciones recientes'**
  String get recentTransactions;

  /// No description provided for @budgetAlerts.
  ///
  /// In es, this message translates to:
  /// **'Alertas de presupuestos'**
  String get budgetAlerts;

  /// No description provided for @noRecentTransactions.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes transacciones.'**
  String get noRecentTransactions;

  /// No description provided for @noBudgetAlerts.
  ///
  /// In es, this message translates to:
  /// **'No hay presupuestos próximos al límite.'**
  String get noBudgetAlerts;

  /// No description provided for @accounts.
  ///
  /// In es, this message translates to:
  /// **'Cuentas'**
  String get accounts;

  /// No description provided for @transactions.
  ///
  /// In es, this message translates to:
  /// **'Transacciones'**
  String get transactions;

  /// No description provided for @categories.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get categories;

  /// No description provided for @account.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get account;

  /// No description provided for @category.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get category;

  /// No description provided for @budgets.
  ///
  /// In es, this message translates to:
  /// **'Presupuestos'**
  String get budgets;

  /// No description provided for @addAccount.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get addAccount;

  /// No description provided for @addTransaction.
  ///
  /// In es, this message translates to:
  /// **'Crear transacción'**
  String get addTransaction;

  /// No description provided for @addCategory.
  ///
  /// In es, this message translates to:
  /// **'Crear categoría'**
  String get addCategory;

  /// No description provided for @addBudget.
  ///
  /// In es, this message translates to:
  /// **'Crear presupuesto'**
  String get addBudget;

  /// No description provided for @editAccount.
  ///
  /// In es, this message translates to:
  /// **'Editar cuenta'**
  String get editAccount;

  /// No description provided for @editTransaction.
  ///
  /// In es, this message translates to:
  /// **'Editar transacción'**
  String get editTransaction;

  /// No description provided for @editCategory.
  ///
  /// In es, this message translates to:
  /// **'Editar categoría'**
  String get editCategory;

  /// No description provided for @editBudget.
  ///
  /// In es, this message translates to:
  /// **'Editar presupuesto'**
  String get editBudget;

  /// No description provided for @accountName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la cuenta'**
  String get accountName;

  /// No description provided for @accountType.
  ///
  /// In es, this message translates to:
  /// **'Tipo de cuenta'**
  String get accountType;

  /// No description provided for @cashAccount.
  ///
  /// In es, this message translates to:
  /// **'Efectivo'**
  String get cashAccount;

  /// No description provided for @bankAccount.
  ///
  /// In es, this message translates to:
  /// **'Bancaria'**
  String get bankAccount;

  /// No description provided for @bankName.
  ///
  /// In es, this message translates to:
  /// **'Banco'**
  String get bankName;

  /// No description provided for @openingBalance.
  ///
  /// In es, this message translates to:
  /// **'Saldo inicial'**
  String get openingBalance;

  /// No description provided for @categoryName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la categoría'**
  String get categoryName;

  /// No description provided for @description.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get description;

  /// No description provided for @amount.
  ///
  /// In es, this message translates to:
  /// **'Monto'**
  String get amount;

  /// No description provided for @budgetLimit.
  ///
  /// In es, this message translates to:
  /// **'Límite'**
  String get budgetLimit;

  /// No description provided for @period.
  ///
  /// In es, this message translates to:
  /// **'Período'**
  String get period;

  /// No description provided for @weekly.
  ///
  /// In es, this message translates to:
  /// **'Semanal'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In es, this message translates to:
  /// **'Mensual'**
  String get monthly;

  /// No description provided for @yearly.
  ///
  /// In es, this message translates to:
  /// **'Anual'**
  String get yearly;

  /// No description provided for @spent.
  ///
  /// In es, this message translates to:
  /// **'Gastado'**
  String get spent;

  /// No description provided for @remaining.
  ///
  /// In es, this message translates to:
  /// **'Restante'**
  String get remaining;

  /// No description provided for @overBudget.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto excedido'**
  String get overBudget;

  /// No description provided for @nearBudgetLimit.
  ///
  /// In es, this message translates to:
  /// **'Cerca del límite del presupuesto'**
  String get nearBudgetLimit;

  /// No description provided for @income.
  ///
  /// In es, this message translates to:
  /// **'Ingreso'**
  String get income;

  /// No description provided for @expense.
  ///
  /// In es, this message translates to:
  /// **'Gasto'**
  String get expense;

  /// No description provided for @transactionDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get transactionDate;

  /// No description provided for @transactionType.
  ///
  /// In es, this message translates to:
  /// **'Tipo de transacción'**
  String get transactionType;

  /// No description provided for @chooseAccount.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una cuenta'**
  String get chooseAccount;

  /// No description provided for @chooseCategory.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una categoría'**
  String get chooseCategory;

  /// No description provided for @chooseBank.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un banco'**
  String get chooseBank;

  /// No description provided for @filterAccount.
  ///
  /// In es, this message translates to:
  /// **'Filtrar por cuenta'**
  String get filterAccount;

  /// No description provided for @filterCategory.
  ///
  /// In es, this message translates to:
  /// **'Filtrar por categoría'**
  String get filterCategory;

  /// No description provided for @allAccounts.
  ///
  /// In es, this message translates to:
  /// **'Todas las cuentas'**
  String get allAccounts;

  /// No description provided for @allCategories.
  ///
  /// In es, this message translates to:
  /// **'Todas las categorías'**
  String get allCategories;

  /// No description provided for @dateRange.
  ///
  /// In es, this message translates to:
  /// **'Rango de fechas'**
  String get dateRange;

  /// No description provided for @clearFilters.
  ///
  /// In es, this message translates to:
  /// **'Limpiar filtros'**
  String get clearFilters;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @confirmDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'Confirmar eliminación'**
  String get confirmDeleteTitle;

  /// No description provided for @confirmDeleteMessage.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que deseas eliminar este elemento?'**
  String get confirmDeleteMessage;

  /// No description provided for @emptyAccounts.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes cuentas.'**
  String get emptyAccounts;

  /// No description provided for @emptyCategories.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes categorías.'**
  String get emptyCategories;

  /// No description provided for @emptyBudgets.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes presupuestos.'**
  String get emptyBudgets;

  /// No description provided for @emptyFilteredTransactions.
  ///
  /// In es, this message translates to:
  /// **'No hay transacciones con esos filtros.'**
  String get emptyFilteredTransactions;

  /// No description provided for @accountInUse.
  ///
  /// In es, this message translates to:
  /// **'No puedes eliminar una cuenta que tiene transacciones.'**
  String get accountInUse;

  /// No description provided for @categoryInUse.
  ///
  /// In es, this message translates to:
  /// **'No puedes eliminar una categoría que está en uso.'**
  String get categoryInUse;

  /// No description provided for @budgetInUse.
  ///
  /// In es, this message translates to:
  /// **'No puedes eliminar este presupuesto mientras tenga transacciones asociadas.'**
  String get budgetInUse;

  /// No description provided for @duplicateCategory.
  ///
  /// In es, this message translates to:
  /// **'Ya existe una categoría con ese nombre.'**
  String get duplicateCategory;

  /// No description provided for @duplicateBudget.
  ///
  /// In es, this message translates to:
  /// **'Ya existe un presupuesto para esa categoría y período.'**
  String get duplicateBudget;

  /// No description provided for @invalidAccount.
  ///
  /// In es, this message translates to:
  /// **'Revisa los datos de la cuenta.'**
  String get invalidAccount;

  /// No description provided for @invalidCategory.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un nombre de categoría.'**
  String get invalidCategory;

  /// No description provided for @invalidTransaction.
  ///
  /// In es, this message translates to:
  /// **'Revisa los datos de la transacción.'**
  String get invalidTransaction;

  /// No description provided for @transactionReferencesUnavailable.
  ///
  /// In es, this message translates to:
  /// **'La cuenta o categoría seleccionada ya no está disponible. Actualiza la pantalla y vuelve a elegirla.'**
  String get transactionReferencesUnavailable;

  /// No description provided for @invalidBudget.
  ///
  /// In es, this message translates to:
  /// **'Revisa los datos del presupuesto.'**
  String get invalidBudget;

  /// No description provided for @financeStorageError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron guardar los datos financieros de forma segura.'**
  String get financeStorageError;

  /// No description provided for @financeDataError.
  ///
  /// In es, this message translates to:
  /// **'Los datos guardados no se pudieron leer. No se modificaron.'**
  String get financeDataError;

  /// No description provided for @financeBackendUnavailable.
  ///
  /// In es, this message translates to:
  /// **'El servicio financiero no está disponible. Comprueba tu conexión e inténtalo de nuevo.'**
  String get financeBackendUnavailable;

  /// No description provided for @financeAuthenticationRequired.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión otra vez para acceder a tus registros financieros en la nube.'**
  String get financeAuthenticationRequired;

  /// No description provided for @financeSyncPending.
  ///
  /// In es, this message translates to:
  /// **'Hay registros financieros locales pendientes de subir antes de continuar en modo solo nube.'**
  String get financeSyncPending;

  /// No description provided for @financeSyncRejected.
  ///
  /// In es, this message translates to:
  /// **'El servicio financiero rechazó el cambio. Revísalo e inténtalo de nuevo.'**
  String get financeSyncRejected;

  /// No description provided for @amountMustBePositive.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un monto mayor que cero.'**
  String get amountMustBePositive;

  /// No description provided for @balanceMustBeNonNegative.
  ///
  /// In es, this message translates to:
  /// **'El saldo inicial no puede ser negativo.'**
  String get balanceMustBeNonNegative;

  /// No description provided for @nameRequired.
  ///
  /// In es, this message translates to:
  /// **'El nombre es obligatorio.'**
  String get nameRequired;

  /// No description provided for @selectAccount.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una cuenta.'**
  String get selectAccount;

  /// No description provided for @selectCategory.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una categoría.'**
  String get selectCategory;

  /// No description provided for @bankRequired.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un banco para la cuenta bancaria.'**
  String get bankRequired;

  /// No description provided for @noAccountsForTransaction.
  ///
  /// In es, this message translates to:
  /// **'Crea una cuenta antes de registrar transacciones.'**
  String get noAccountsForTransaction;

  /// No description provided for @noCategoriesForTransaction.
  ///
  /// In es, this message translates to:
  /// **'Crea una categoría antes de registrar transacciones.'**
  String get noCategoriesForTransaction;

  /// No description provided for @budgetProgress.
  ///
  /// In es, this message translates to:
  /// **'{spent} de {limit}'**
  String budgetProgress(Object spent, Object limit);

  /// No description provided for @transactionDescriptionHint.
  ///
  /// In es, this message translates to:
  /// **'Nota (opcional)'**
  String get transactionDescriptionHint;

  /// No description provided for @noBudgetForCategory.
  ///
  /// In es, this message translates to:
  /// **'Sin presupuesto'**
  String get noBudgetForCategory;

  /// No description provided for @balance.
  ///
  /// In es, this message translates to:
  /// **'Saldo'**
  String get balance;

  /// No description provided for @startDate.
  ///
  /// In es, this message translates to:
  /// **'Desde'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In es, this message translates to:
  /// **'Hasta'**
  String get endDate;

  /// No description provided for @selectedDateRange.
  ///
  /// In es, this message translates to:
  /// **'{start} – {end}'**
  String selectedDateRange(Object start, Object end);

  /// No description provided for @profile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get profile;

  /// No description provided for @name.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get name;

  /// No description provided for @nameNotSet.
  ///
  /// In es, this message translates to:
  /// **'Sin nombre'**
  String get nameNotSet;

  /// No description provided for @language.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @spanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get spanish;

  /// No description provided for @english.
  ///
  /// In es, this message translates to:
  /// **'Inglés'**
  String get english;

  /// No description provided for @editProfile.
  ///
  /// In es, this message translates to:
  /// **'Editar perfil'**
  String get editProfile;

  /// No description provided for @changePassword.
  ///
  /// In es, this message translates to:
  /// **'Cambiar contraseña'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In es, this message translates to:
  /// **'Contraseña actual'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In es, this message translates to:
  /// **'Nueva contraseña'**
  String get newPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In es, this message translates to:
  /// **'Confirmar nueva contraseña'**
  String get confirmNewPassword;

  /// No description provided for @currentPasswordRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu contraseña actual.'**
  String get currentPasswordRequired;

  /// No description provided for @reauthenticationRequired.
  ///
  /// In es, this message translates to:
  /// **'Vuelve a iniciar sesión para completar esta acción.'**
  String get reauthenticationRequired;

  /// No description provided for @profileUpdated.
  ///
  /// In es, this message translates to:
  /// **'El perfil se actualizó correctamente.'**
  String get profileUpdated;

  /// No description provided for @emailVerificationSent.
  ///
  /// In es, this message translates to:
  /// **'El nombre se actualizó. Confirma el cambio de correo desde el enlace enviado a la nueva dirección.'**
  String get emailVerificationSent;

  /// No description provided for @passwordChanged.
  ///
  /// In es, this message translates to:
  /// **'La contraseña se cambió correctamente.'**
  String get passwordChanged;

  /// No description provided for @profileLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el perfil.'**
  String get profileLoadError;

  /// No description provided for @languageSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el idioma seleccionado.'**
  String get languageSaveError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
