import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations_context.dart';
import '../domain/finance_models.dart';
import 'finance_forms.dart';
import 'finance_providers.dart';
import 'finance_widgets.dart';

class BudgetsPage extends ConsumerWidget {
  const BudgetsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(financeSnapshotProvider);
    final saving = ref.watch(financeControllerProvider);
    final localizations = context.l10n;

    return FinanceScaffold(
      title: localizations.budgets,
      section: FinanceSection.budgets,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: saving ? null : () => _editBudget(context, ref),
        icon: const Icon(Icons.add),
        label: Text(localizations.addBudget),
      ),
      body: snapshot.when(
        loading: () => const FinanceLoadingView(),
        error: (error, stackTrace) => FinanceErrorView(
          message: error is FinanceLoadException
              ? financeFailureMessage(context, error.failure)
              : localizations.financeStorageError,
        ),
        data: (data) {
          if (data.budgets.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  localizations.emptyBudgets,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              for (final budget in data.budgets)
                _BudgetCard(
                  snapshot: data,
                  budget: budget,
                  categoryName: _categoryName(data, budget.categoryId),
                  onEdit: () => _editBudget(context, ref, data, budget),
                  onDelete: () => _deleteBudget(context, ref, budget),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _editBudget(
    BuildContext context,
    WidgetRef ref, [
    FinanceSnapshot? snapshot,
    FinanceBudget? budget,
  ]) async {
    final FinanceSnapshot data;
    if (snapshot == null) {
      data = await ref.read(financeSnapshotProvider.future);
    } else {
      data = snapshot;
    }
    if (!context.mounted) return;
    if (data.categories.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.emptyCategories)));
      return;
    }

    final updated = await showBudgetEditor(
      context,
      categories: data.categories,
      budget: budget,
    );
    if (updated == null || !context.mounted) return;
    final failure = await ref
        .read(financeControllerProvider.notifier)
        .saveBudget(updated);
    if (context.mounted && failure != null) {
      showFinanceFailure(context, failure);
    }
  }

  Future<void> _deleteBudget(
    BuildContext context,
    WidgetRef ref,
    FinanceBudget budget,
  ) async {
    if (!await confirmFinanceDelete(context) || !context.mounted) return;
    final failure = await ref
        .read(financeControllerProvider.notifier)
        .deleteBudget(budget.id);
    if (context.mounted && failure != null) {
      showFinanceFailure(context, failure);
    }
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({
    required this.snapshot,
    required this.budget,
    required this.categoryName,
    required this.onEdit,
    required this.onDelete,
  });

  final FinanceSnapshot snapshot;
  final FinanceBudget budget;
  final String categoryName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final localizations = context.l10n;
    final summary = FinanceBudgetSummary.calculate(
      snapshot,
      budget,
      DateTime.now(),
    );
    final overLimit = summary.isOverLimit;
    final colorScheme = Theme.of(context).colorScheme;
    final statusColor = overLimit
        ? colorScheme.error
        : summary.progress >= 0.8
        ? colorScheme.tertiary
        : colorScheme.primary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    categoryName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: localizations.edit,
                  onSelected: (action) {
                    if (action == 'edit') onEdit();
                    if (action == 'delete') onDelete();
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text(localizations.edit),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(localizations.delete),
                    ),
                  ],
                ),
              ],
            ),
            Text(budgetPeriodLabel(context, budget.period.name)),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: summary.progress,
              color: statusColor,
            ),
            const SizedBox(height: 8),
            Text(
              localizations.budgetProgress(
                formatMoney(context, summary.spentMinorUnits),
                formatMoney(context, budget.limitMinorUnits),
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              overLimit
                  ? localizations.overBudget
                  : '${localizations.remaining}: '
                        '${formatMoney(context, summary.remainingMinorUnits)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (!overLimit && summary.progress >= 0.8)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  localizations.nearBudgetLimit,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: statusColor),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String _categoryName(FinanceSnapshot snapshot, String categoryId) {
  for (final category in snapshot.categories) {
    if (category.id == categoryId) return category.name;
  }
  return '';
}
