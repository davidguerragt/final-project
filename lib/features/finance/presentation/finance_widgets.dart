import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations_context.dart';
import '../../auth/presentation/providers/auth_providers.dart';
import '../../auth/presentation/widgets/auth_failure_message.dart';
import '../domain/finance_repository.dart';
import 'finance_providers.dart';

String formatMoney(BuildContext context, int minorUnits) {
  final locale = Localizations.localeOf(context).toString();
  final amount = NumberFormat(
    '#,##0.00',
    locale,
  ).format(minorUnits.abs() / 100);
  return minorUnits < 0 ? '-$amount' : amount;
}

int? parsePositiveAmount(String value) {
  final normalized = value.trim().replaceAll(',', '.');
  final amount = double.tryParse(normalized);
  if (amount == null || !amount.isFinite || amount <= 0) return null;
  return (amount * 100).round();
}

String financeFailureMessage(BuildContext context, FinanceFailure failure) {
  final localizations = context.l10n;
  // ignore: avoid_print
  print('financeFailureMessage: $failure');
  return switch (failure) {
    FinanceFailure.invalidAccount => localizations.invalidAccount,
    FinanceFailure.invalidCategory => localizations.invalidCategory,
    FinanceFailure.invalidTransaction => localizations.invalidTransaction,
    FinanceFailure.invalidTransactionReferences =>
      localizations.transactionReferencesUnavailable,
    FinanceFailure.invalidBudget => localizations.invalidBudget,
    FinanceFailure.duplicateCategory => localizations.duplicateCategory,
    FinanceFailure.duplicateBudget => localizations.duplicateBudget,
    FinanceFailure.accountInUse => localizations.accountInUse,
    FinanceFailure.categoryInUse => localizations.categoryInUse,
    FinanceFailure.budgetInUse => localizations.budgetInUse,
    FinanceFailure.storageUnavailable => localizations.financeStorageError,
    FinanceFailure.invalidStoredData => localizations.financeDataError,
    FinanceFailure.backendUnavailable =>
      localizations.financeBackendUnavailable,
    FinanceFailure.authenticationRequired =>
      localizations.financeAuthenticationRequired,
    FinanceFailure.syncPending => localizations.financeSyncPending,
    FinanceFailure.syncRejected => localizations.financeSyncRejected,
  };
}

void showFinanceFailure(BuildContext context, FinanceFailure failure) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(financeFailureMessage(context, failure))),
  );
}

Future<bool> confirmFinanceDelete(BuildContext context) async {
  final localizations = context.l10n;
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(localizations.confirmDeleteTitle),
          content: Text(localizations.confirmDeleteMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(localizations.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(localizations.delete),
            ),
          ],
        ),
      ) ??
      false;
}

enum FinanceSection { home, accounts, transactions, categories, budgets }

class FinanceScaffold extends ConsumerWidget {
  const FinanceScaffold({
    required this.title,
    required this.section,
    required this.body,
    this.floatingActionButton,
    super.key,
  });

  final String title;
  final FinanceSection section;
  final Widget body;
  final Widget? floatingActionButton;

  static const _routes = [
    '/home',
    '/accounts',
    '/transactions',
    '/categories',
    '/budgets',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = context.l10n;
    final snapshotRefresh = ref.watch(financeSnapshotRefreshProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: localizations.profile,
            onPressed: () => context.go('/profile'),
            icon: const Icon(Icons.person_outline),
          ),
          IconButton(
            tooltip: localizations.signOut,
            onPressed: () async {
              final failure = await ref
                  .read(authControllerProvider.notifier)
                  .signOut();
              if (!context.mounted) return;
              if (failure != null) {
                final authRepository = ref.read(authRepositoryProvider);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(authFailureMessage(context, failure))),
                );
                if (authRepository.currentUser == null) {
                  ref.invalidate(financeRepositoryProvider);
                  ref.invalidate(financeSnapshotProvider);
                  context.go('/sign-in');
                }
                return;
              }
              ref.invalidate(financeRepositoryProvider);
              ref.invalidate(financeSnapshotProvider);
              context.go('/sign-in');
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          if (snapshotRefresh.isRefreshing)
            const LinearProgressIndicator(minHeight: 2),
          if (snapshotRefresh.failure != null)
            Container(
              width: double.infinity,
              color: Theme.of(context).colorScheme.errorContainer,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                financeFailureMessage(context, snapshotRefresh.failure!),
              ),
            ),
          Expanded(child: body),
        ],
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: NavigationBar(
        selectedIndex: section.index,
        onDestinationSelected: (index) => context.go(_routes[index]),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: localizations.homeNav,
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: const Icon(Icons.account_balance_wallet),
            label: localizations.accounts,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: localizations.transactions,
          ),
          NavigationDestination(
            icon: const Icon(Icons.category_outlined),
            selectedIcon: const Icon(Icons.category),
            label: localizations.categories,
          ),
          NavigationDestination(
            icon: const Icon(Icons.pie_chart_outline),
            selectedIcon: const Icon(Icons.pie_chart),
            label: localizations.budgets,
          ),
        ],
      ),
    );
  }
}

class FinanceLoadingView extends StatelessWidget {
  const FinanceLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class FinanceErrorView extends StatelessWidget {
  const FinanceErrorView({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }
}

String accountTypeLabel(BuildContext context, String type) {
  return type == 'cash' ? context.l10n.cashAccount : context.l10n.bankAccount;
}

String transactionTypeLabel(BuildContext context, String type) {
  return type == 'income' ? context.l10n.income : context.l10n.expense;
}

String budgetPeriodLabel(BuildContext context, String period) {
  return switch (period) {
    'weekly' => context.l10n.weekly,
    'yearly' => context.l10n.yearly,
    _ => context.l10n.monthly,
  };
}
