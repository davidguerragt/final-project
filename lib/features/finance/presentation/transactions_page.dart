import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations_context.dart';
import '../domain/finance_models.dart';
import '../domain/finance_repository.dart';
import 'finance_forms.dart';
import 'finance_providers.dart';
import 'finance_widgets.dart';

class TransactionsPage extends ConsumerStatefulWidget {
  const TransactionsPage({super.key});

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  String? _accountFilter;
  String? _categoryFilter;
  DateTimeRange? _dateRange;

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(financeSnapshotProvider);
    final saving = ref.watch(financeControllerProvider);
    final localizations = context.l10n;

    return FinanceScaffold(
      title: localizations.transactions,
      section: FinanceSection.transactions,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: saving ? null : () => _editTransaction(context),
        icon: const Icon(Icons.add),
        label: Text(localizations.addTransaction),
      ),
      body: snapshot.when(
        loading: () => const FinanceLoadingView(),
        error: (error, stackTrace) => FinanceErrorView(
          message: error is FinanceLoadException
              ? financeFailureMessage(context, error.failure)
              : localizations.financeStorageError,
        ),
        data: (data) {
          final transactions = data.recentTransactions.where((transaction) {
            if (_accountFilter != null &&
                transaction.accountId != _accountFilter) {
              return false;
            }
            if (_categoryFilter != null &&
                transaction.categoryId != _categoryFilter) {
              return false;
            }
            if (_dateRange != null) {
              final start = DateTime(
                _dateRange!.start.year,
                _dateRange!.start.month,
                _dateRange!.start.day,
              );
              final endExclusive = DateTime(
                _dateRange!.end.year,
                _dateRange!.end.month,
                _dateRange!.end.day + 1,
              );
              if (transaction.date.isBefore(start) ||
                  !transaction.date.isBefore(endExclusive)) {
                return false;
              }
            }
            return true;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String?>(
                            initialValue: _accountFilter,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: localizations.filterAccount,
                              isDense: true,
                            ),
                            items: [
                              DropdownMenuItem<String?>(
                                value: null,
                                child: Text(localizations.allAccounts),
                              ),
                              ...data.accounts.map(
                                (account) => DropdownMenuItem<String?>(
                                  value: account.id,
                                  child: Text(account.name),
                                ),
                              ),
                            ],
                            onChanged: (value) =>
                                setState(() => _accountFilter = value),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String?>(
                            initialValue: _categoryFilter,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: localizations.filterCategory,
                              isDense: true,
                            ),
                            items: [
                              DropdownMenuItem<String?>(
                                value: null,
                                child: Text(localizations.allCategories),
                              ),
                              ...data.categories.map(
                                (category) => DropdownMenuItem<String?>(
                                  value: category.id,
                                  child: Text(category.name),
                                ),
                              ),
                            ],
                            onChanged: (value) =>
                                setState(() => _categoryFilter = value),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _chooseDateRange,
                            icon: const Icon(Icons.date_range),
                            label: Text(
                              _dateRange == null
                                  ? localizations.dateRange
                                  : localizations.selectedDateRange(
                                      DateFormat.yMd(
                                        Localizations.localeOf(
                                          context,
                                        ).toString(),
                                      ).format(_dateRange!.start),
                                      DateFormat.yMd(
                                        Localizations.localeOf(
                                          context,
                                        ).toString(),
                                      ).format(_dateRange!.end),
                                    ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        if (_accountFilter != null ||
                            _categoryFilter != null ||
                            _dateRange != null)
                          IconButton(
                            tooltip: localizations.clearFilters,
                            onPressed: () => setState(() {
                              _accountFilter = null;
                              _categoryFilter = null;
                              _dateRange = null;
                            }),
                            icon: const Icon(Icons.filter_alt_off),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: transactions.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            data.transactions.isEmpty
                                ? localizations.noRecentTransactions
                                : localizations.emptyFilteredTransactions,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: transactions.length,
                        itemBuilder: (context, index) {
                          final transaction = transactions[index];
                          return _TransactionCard(
                            transaction: transaction,
                            accountName: _accountName(data, transaction),
                            categoryName: _categoryName(data, transaction),
                            onEdit: () => _editTransaction(
                              context,
                              transaction: transaction,
                              accounts: data.accounts,
                              categories: data.categories,
                            ),
                            onDelete: () =>
                                _deleteTransaction(context, transaction),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _chooseDateRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: now.add(const Duration(days: 3650)),
      initialDateRange: _dateRange,
    );
    if (range != null && mounted) setState(() => _dateRange = range);
  }

  Future<void> _editTransaction(
    BuildContext context, {
    FinanceTransaction? transaction,
    List<FinanceAccount>? accounts,
    List<FinanceCategory>? categories,
  }) async {
    final snapshot = await ref.read(financeSnapshotProvider.future);
    if (!context.mounted) return;
    final availableAccounts = accounts ?? snapshot.accounts;
    final availableCategories = categories ?? snapshot.categories;
    if (availableAccounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.noAccountsForTransaction)),
      );
      return;
    }
    if (availableCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.noCategoriesForTransaction)),
      );
      return;
    }

    final updated = await showTransactionEditor(
      context,
      accounts: availableAccounts,
      categories: availableCategories,
      transaction: transaction,
    );
    if (updated == null || !context.mounted) return;
    final controller = ref.read(financeControllerProvider.notifier);
    var failure = await controller.saveTransaction(updated);
    if (!context.mounted) return;
    if (failure == FinanceFailure.invalidTransactionReferences) {
      FinanceSnapshot refreshed;
      try {
        refreshed = await ref.read(financeSnapshotProvider.future);
      } on FinanceLoadException catch (error) {
        if (context.mounted) showFinanceFailure(context, error.failure);
        return;
      }
      if (!context.mounted) return;

      final refreshedTransaction = _refreshTransactionReferences(
        updated,
        availableAccounts,
        availableCategories,
        refreshed,
      );
      if (refreshedTransaction != null) {
        failure = await controller.saveTransaction(refreshedTransaction);
      }
    }
    if (context.mounted && failure != null) {
      showFinanceFailure(context, failure);
    }
  }

  Future<void> _deleteTransaction(
    BuildContext context,
    FinanceTransaction transaction,
  ) async {
    if (!await confirmFinanceDelete(context) || !context.mounted) return;
    final failure = await ref
        .read(financeControllerProvider.notifier)
        .deleteTransaction(transaction.id);
    if (context.mounted && failure != null) {
      showFinanceFailure(context, failure);
    }
  }
}

FinanceTransaction? _refreshTransactionReferences(
  FinanceTransaction transaction,
  List<FinanceAccount> previousAccounts,
  List<FinanceCategory> previousCategories,
  FinanceSnapshot refreshed,
) {
  final accountId = _resolveAccountId(
    transaction.accountId,
    previousAccounts,
    refreshed.accounts,
  );
  final categoryId = _resolveCategoryId(
    transaction.categoryId,
    previousCategories,
    refreshed.categories,
  );
  if (accountId == null || categoryId == null) return null;
  return transaction.copyWith(accountId: accountId, categoryId: categoryId);
}

String? _resolveAccountId(
  String selectedId,
  List<FinanceAccount> previous,
  List<FinanceAccount> current,
) {
  if (current.any((account) => account.id == selectedId)) return selectedId;
  final selected = previous.where((account) => account.id == selectedId);
  if (selected.length != 1) return null;
  final account = selected.single;
  final matches = current.where(
    (candidate) =>
        candidate.name.trim() == account.name.trim() &&
        candidate.type == account.type &&
        candidate.bankName?.trim() == account.bankName?.trim(),
  );
  return matches.length == 1 ? matches.single.id : null;
}

String? _resolveCategoryId(
  String selectedId,
  List<FinanceCategory> previous,
  List<FinanceCategory> current,
) {
  if (current.any((category) => category.id == selectedId)) return selectedId;
  final selected = previous.where((category) => category.id == selectedId);
  if (selected.length != 1) return null;
  final name = selected.single.name.trim().toLowerCase();
  final matches = current.where(
    (category) => category.name.trim().toLowerCase() == name,
  );
  return matches.length == 1 ? matches.single.id : null;
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({
    required this.transaction,
    required this.accountName,
    required this.categoryName,
    required this.onEdit,
    required this.onDelete,
  });

  final FinanceTransaction transaction;
  final String accountName;
  final String categoryName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final localizations = context.l10n;
    final isIncome = transaction.type == FinanceTransactionType.income;
    return Card(
      child: ListTile(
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
          '$categoryName · $accountName · '
          '${DateFormat.yMd(Localizations.localeOf(context).toString()).format(transaction.date)}',
        ),
        trailing: PopupMenuButton<String>(
          tooltip: localizations.edit,
          onSelected: (action) {
            if (action == 'edit') onEdit();
            if (action == 'delete') onDelete();
          },
          itemBuilder: (context) => [
            PopupMenuItem(value: 'edit', child: Text(localizations.edit)),
            PopupMenuItem(value: 'delete', child: Text(localizations.delete)),
          ],
          child: Text(
            '${isIncome ? '+' : '-'}${formatMoney(context, transaction.amountMinorUnits)}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
      ),
    );
  }
}

String _accountName(FinanceSnapshot snapshot, FinanceTransaction transaction) {
  for (final account in snapshot.accounts) {
    if (account.id == transaction.accountId) return account.name;
  }
  return '';
}

String _categoryName(FinanceSnapshot snapshot, FinanceTransaction transaction) {
  for (final category in snapshot.categories) {
    if (category.id == transaction.categoryId) return category.name;
  }
  return '';
}
