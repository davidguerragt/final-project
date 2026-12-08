import 'package:final_project/features/finance/domain/finance_models.dart';
import 'package:final_project/features/finance/presentation/finance_forms.dart';
import 'package:final_project/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'editing a transaction with stale references uses available account and category',
    (tester) async {
      const accountId = 'c0d4ab59-cdce-4b79-9a75-2f96e37814e2';
      const categoryId = '687fad1a-0f7d-471c-b386-9a7d27b69f83';
      FinanceTransaction? editedTransaction;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  editedTransaction = await showTransactionEditor(
                    context,
                    accounts: const [
                      FinanceAccount(
                        id: accountId,
                        name: 'Cash',
                        type: FinanceAccountType.cash,
                        initialBalanceMinorUnits: 0,
                      ),
                    ],
                    categories: const [
                      FinanceCategory(
                        id: categoryId,
                        name: 'Food',
                        description: '',
                      ),
                    ],
                    transaction: FinanceTransaction(
                      id: 'a0f4e3e1-9c2a-4daf-a3b6-ae0c47e13f85',
                      accountId: 'legacy-account',
                      categoryId: 'legacy-category',
                      type: FinanceTransactionType.expense,
                      amountMinorUnits: 1250,
                      date: DateTime.utc(2026, 12, 1),
                    ),
                  );
                },
                child: const Text('Open editor'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open editor'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(editedTransaction?.accountId, accountId);
      expect(editedTransaction?.categoryId, categoryId);
    },
  );
}
