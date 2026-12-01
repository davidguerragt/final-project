import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations_context.dart';
import '../domain/finance_models.dart';
import 'finance_forms.dart';
import 'finance_providers.dart';
import 'finance_widgets.dart';

class AccountsPage extends ConsumerWidget {
  const AccountsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(financeSnapshotProvider);
    final saving = ref.watch(financeControllerProvider);
    final localizations = context.l10n;

    return FinanceScaffold(
      title: localizations.accounts,
      section: FinanceSection.accounts,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: saving ? null : () => _editAccount(context, ref),
        icon: const Icon(Icons.add),
        label: Text(localizations.addAccount),
      ),
      body: snapshot.when(
        loading: () => const FinanceLoadingView(),
        error: (error, stackTrace) => FinanceErrorView(
          message: error is FinanceLoadException
              ? financeFailureMessage(context, error.failure)
              : localizations.financeStorageError,
        ),
        data: (data) {
          if (data.accounts.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  localizations.emptyAccounts,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.account_balance_wallet),
                  title: Text(localizations.totalBalance),
                  trailing: Text(
                    formatMoney(context, data.totalBalanceMinorUnits),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              for (final account in data.accounts)
                Card(
                  child: ListTile(
                    leading: Icon(
                      account.type == FinanceAccountType.cash
                          ? Icons.payments_outlined
                          : Icons.account_balance_outlined,
                    ),
                    title: Text(account.name),
                    subtitle: Text(
                      [
                        accountTypeLabel(context, account.type.name),
                        if (account.bankName != null) account.bankName!,
                      ].join(' · '),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formatMoney(
                            context,
                            data.accountBalanceMinorUnits(account.id),
                          ),
                        ),
                        PopupMenuButton<String>(
                          tooltip: localizations.edit,
                          onSelected: (action) async {
                            if (action == 'edit') {
                              await _editAccount(
                                context,
                                ref,
                                account: account,
                              );
                            } else if (action == 'delete') {
                              await _deleteAccount(context, ref, account);
                            }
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
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _editAccount(
    BuildContext context,
    WidgetRef ref, {
    FinanceAccount? account,
  }) async {
    final updated = await showAccountEditor(context, account: account);
    if (updated == null || !context.mounted) return;
    final failure = await ref
        .read(financeControllerProvider.notifier)
        .saveAccount(updated);
    if (context.mounted && failure != null) {
      showFinanceFailure(context, failure);
    }
  }

  Future<void> _deleteAccount(
    BuildContext context,
    WidgetRef ref,
    FinanceAccount account,
  ) async {
    if (!await confirmFinanceDelete(context) || !context.mounted) return;
    final failure = await ref
        .read(financeControllerProvider.notifier)
        .deleteAccount(account.id);
    if (context.mounted && failure != null) {
      showFinanceFailure(context, failure);
    }
  }
}
