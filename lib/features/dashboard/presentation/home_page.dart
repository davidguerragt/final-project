import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations_context.dart';
import '../../auth/presentation/providers/auth_providers.dart';
import '../../finance/domain/finance_models.dart';
import '../../finance/presentation/finance_providers.dart';
import '../../finance/presentation/finance_widgets.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(financeSnapshotProvider);
    final localizations = context.l10n;
    final authState = ref.watch(authStateProvider);
    final userEmail = authState.value?.email;

    return FinanceScaffold(
      title: localizations.homeTitle,
      section: FinanceSection.home,
      body: snapshot.when(
        loading: () => const FinanceLoadingView(),
        error: (error, stackTrace) => FinanceErrorView(
          message: error is FinanceLoadException
              ? financeFailureMessage(context, error.failure)
              : localizations.financeStorageError,
        ),
        data: (data) => _DashboardContent(snapshot: data, userEmail: userEmail),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.snapshot, this.userEmail});

  final FinanceSnapshot snapshot;
  final String? userEmail;

  @override
  Widget build(BuildContext context) {
    final localizations = context.l10n;
    final recent = snapshot.recentTransactions.take(5).toList();
    final budgetAlerts = snapshot.budgets
        .map(
          (budget) =>
              FinanceBudgetSummary.calculate(snapshot, budget, DateTime.now()),
        )
        .where((summary) => summary.progress >= 0.8)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (userEmail != null && userEmail!.isNotEmpty) ...[
          Text(
            '${localizations.welcome}, $userEmail',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
        ],
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizations.totalBalance,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  formatMoney(context, snapshot.totalBalanceMinorUnits),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          localizations.accounts,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _QuickLink(
              label: localizations.accounts,
              icon: Icons.account_balance_wallet_outlined,
              route: '/accounts',
            ),
            _QuickLink(
              label: localizations.transactions,
              icon: Icons.receipt_long_outlined,
              route: '/transactions',
            ),
            _QuickLink(
              label: localizations.categories,
              icon: Icons.category_outlined,
              route: '/categories',
            ),
            _QuickLink(
              label: localizations.budgets,
              icon: Icons.pie_chart_outline,
              route: '/budgets',
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                localizations.recentTransactions,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TextButton(
              onPressed: () => context.go('/transactions'),
              child: Text(localizations.transactions),
            ),
          ],
        ),
        if (recent.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(localizations.noRecentTransactions),
          )
        else
          for (final transaction in recent)
            _RecentTransactionTile(
              transaction: transaction,
              categoryName: _findCategoryName(snapshot, transaction.categoryId),
            ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                localizations.budgetAlerts,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TextButton(
              onPressed: () => context.go('/budgets'),
              child: Text(localizations.budgets),
            ),
          ],
        ),
        if (budgetAlerts.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(localizations.noBudgetAlerts),
          )
        else
          for (final summary in budgetAlerts)
            Card(
              child: ListTile(
                leading: Icon(
                  summary.isOverLimit
                      ? Icons.warning_amber_rounded
                      : Icons.notifications_active_outlined,
                  color: summary.isOverLimit
                      ? Theme.of(context).colorScheme.error
                      : Theme.of(context).colorScheme.tertiary,
                ),
                title: Text(
                  _findCategoryName(snapshot, summary.budget.categoryId),
                ),
                subtitle: Text(
                  '${formatMoney(context, summary.spentMinorUnits)} / '
                  '${formatMoney(context, summary.budget.limitMinorUnits)}',
                ),
                trailing: Icon(
                  Icons.chevron_right,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                onTap: () => context.go('/budgets'),
              ),
            ),
      ],
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({
    required this.label,
    required this.icon,
    required this.route,
  });

  final String label;
  final IconData icon;
  final String route;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onPressed: () => context.go(route),
    );
  }
}

class _RecentTransactionTile extends StatelessWidget {
  const _RecentTransactionTile({
    required this.transaction,
    required this.categoryName,
  });

  final FinanceTransaction transaction;
  final String categoryName;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == FinanceTransactionType.income;
    return Card(
      child: ListTile(
        dense: true,
        leading: Icon(
          isIncome ? Icons.south_west : Icons.north_east,
          color: isIncome
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.error,
        ),
        title: Text(
          transaction.description.isEmpty
              ? categoryName
              : transaction.description,
        ),
        subtitle: Text(
          '${categoryName.isEmpty ? context.l10n.categories : categoryName} · '
          '${DateFormat.yMd(Localizations.localeOf(context).toString()).format(transaction.date)}',
        ),
        trailing: Text(
          '${isIncome ? '+' : '-'}${formatMoney(context, transaction.amountMinorUnits)}',
        ),
      ),
    );
  }
}

String _findCategoryName(FinanceSnapshot snapshot, String categoryId) {
  for (final category in snapshot.categories) {
    if (category.id == categoryId) return category.name;
  }
  return '';
}
