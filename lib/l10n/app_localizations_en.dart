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

  @override
  String get homeTitle => 'Financial overview';

  @override
  String get homeNav => 'Home';

  @override
  String get totalBalance => 'Total balance';

  @override
  String get recentTransactions => 'Recent transactions';

  @override
  String get budgetAlerts => 'Budget alerts';

  @override
  String get noRecentTransactions => 'You have no transactions yet.';

  @override
  String get noBudgetAlerts => 'No budgets are close to their limit.';

  @override
  String get accounts => 'Accounts';

  @override
  String get transactions => 'Transactions';

  @override
  String get categories => 'Categories';

  @override
  String get account => 'Account';

  @override
  String get category => 'Category';

  @override
  String get budgets => 'Budgets';

  @override
  String get addAccount => 'Create account';

  @override
  String get addTransaction => 'Create transaction';

  @override
  String get addCategory => 'Create category';

  @override
  String get addBudget => 'Create budget';

  @override
  String get editAccount => 'Edit account';

  @override
  String get editTransaction => 'Edit transaction';

  @override
  String get editCategory => 'Edit category';

  @override
  String get editBudget => 'Edit budget';

  @override
  String get accountName => 'Account name';

  @override
  String get accountType => 'Account type';

  @override
  String get cashAccount => 'Cash';

  @override
  String get bankAccount => 'Bank';

  @override
  String get bankName => 'Bank';

  @override
  String get openingBalance => 'Opening balance';

  @override
  String get categoryName => 'Category name';

  @override
  String get description => 'Description';

  @override
  String get amount => 'Amount';

  @override
  String get budgetLimit => 'Limit';

  @override
  String get period => 'Period';

  @override
  String get weekly => 'Weekly';

  @override
  String get monthly => 'Monthly';

  @override
  String get yearly => 'Yearly';

  @override
  String get spent => 'Spent';

  @override
  String get remaining => 'Remaining';

  @override
  String get overBudget => 'Over budget';

  @override
  String get nearBudgetLimit => 'Budget nearing its limit';

  @override
  String get income => 'Income';

  @override
  String get expense => 'Expense';

  @override
  String get transactionDate => 'Date';

  @override
  String get transactionType => 'Transaction type';

  @override
  String get chooseAccount => 'Select an account';

  @override
  String get chooseCategory => 'Select a category';

  @override
  String get chooseBank => 'Select a bank';

  @override
  String get filterAccount => 'Filter by account';

  @override
  String get filterCategory => 'Filter by category';

  @override
  String get allAccounts => 'All accounts';

  @override
  String get allCategories => 'All categories';

  @override
  String get dateRange => 'Date range';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get confirmDeleteTitle => 'Confirm deletion';

  @override
  String get confirmDeleteMessage =>
      'Are you sure you want to delete this item?';

  @override
  String get emptyAccounts => 'You have no accounts yet.';

  @override
  String get emptyCategories => 'You have no categories yet.';

  @override
  String get emptyBudgets => 'You have no budgets yet.';

  @override
  String get emptyFilteredTransactions =>
      'No transactions match these filters.';

  @override
  String get accountInUse =>
      'You cannot delete an account that has transactions.';

  @override
  String get categoryInUse => 'You cannot delete a category that is in use.';

  @override
  String get budgetInUse =>
      'You cannot delete this budget while it has associated transactions.';

  @override
  String get duplicateCategory => 'A category with that name already exists.';

  @override
  String get duplicateBudget =>
      'A budget already exists for that category and period.';

  @override
  String get invalidAccount => 'Check the account details.';

  @override
  String get invalidCategory => 'Enter a category name.';

  @override
  String get invalidTransaction => 'Check the transaction details.';

  @override
  String get transactionReferencesUnavailable =>
      'The selected account or category is no longer available. Refresh the screen and choose it again.';

  @override
  String get invalidBudget => 'Check the budget details.';

  @override
  String get financeStorageError =>
      'The finance data could not be saved securely.';

  @override
  String get financeDataError =>
      'Saved data could not be read. It was not changed.';

  @override
  String get financeBackendUnavailable =>
      'The finance service is unavailable. Check your connection and try again.';

  @override
  String get financeAuthenticationRequired =>
      'Sign in again to access your cloud finance records.';

  @override
  String get financeSyncPending =>
      'Legacy finance records are waiting to be uploaded before cloud-only access can continue.';

  @override
  String get financeSyncRejected =>
      'The finance service rejected the change. Review it and try again.';

  @override
  String get amountMustBePositive => 'Enter an amount greater than zero.';

  @override
  String get balanceMustBeNonNegative =>
      'The opening balance cannot be negative.';

  @override
  String get nameRequired => 'A name is required.';

  @override
  String get selectAccount => 'Select an account.';

  @override
  String get selectCategory => 'Select a category.';

  @override
  String get bankRequired => 'Select a bank for this bank account.';

  @override
  String get noAccountsForTransaction =>
      'Create an account before adding transactions.';

  @override
  String get noCategoriesForTransaction =>
      'Create a category before adding transactions.';

  @override
  String budgetProgress(Object spent, Object limit) {
    return '$spent of $limit';
  }

  @override
  String get transactionDescriptionHint => 'Note (optional)';

  @override
  String get noBudgetForCategory => 'No budget';

  @override
  String get balance => 'Balance';

  @override
  String get startDate => 'From';

  @override
  String get endDate => 'To';

  @override
  String selectedDateRange(Object start, Object end) {
    return '$start – $end';
  }

  @override
  String get profile => 'Profile';

  @override
  String get name => 'Name';

  @override
  String get nameNotSet => 'No name set';

  @override
  String get language => 'Language';

  @override
  String get spanish => 'Spanish';

  @override
  String get english => 'English';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get currentPasswordRequired => 'Enter your current password.';

  @override
  String get reauthenticationRequired =>
      'Sign in again to complete this action.';

  @override
  String get profileUpdated => 'Your profile was updated.';

  @override
  String get emailVerificationSent =>
      'Your name was updated. Confirm the email change using the link sent to your new address.';

  @override
  String get passwordChanged => 'Your password was changed.';

  @override
  String get profileLoadError => 'The profile could not be loaded.';

  @override
  String get languageSaveError => 'The selected language could not be saved.';
}
