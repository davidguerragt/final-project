import 'dart:convert';

import 'package:final_project/features/finance/data/secure_finance_repository.dart';
import 'package:final_project/features/finance/domain/finance_id.dart';
import 'package:final_project/features/finance/domain/finance_models.dart';
import 'package:final_project/features/finance/domain/finance_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SecureFinanceRepository', () {
    late _MemoryFinanceStore store;
    late SecureFinanceRepository repository;

    setUp(() {
      store = _MemoryFinanceStore();
      repository = SecureFinanceRepository(userId: 'user-1', store: store);
    });

    test(
      'persists data per user and derives account balances from entries',
      () async {
        await _save(
          repository.saveAccount(
            const FinanceAccount(
              id: 'cash',
              name: 'Cash',
              type: FinanceAccountType.cash,
              initialBalanceMinorUnits: 10000,
            ),
          ),
        );
        await _save(
          repository.saveCategory(
            const FinanceCategory(
              id: 'food',
              name: 'Food',
              description: 'Meals',
            ),
          ),
        );
        await _save(
          repository.saveTransaction(
            FinanceTransaction(
              id: 'expense',
              accountId: 'cash',
              categoryId: 'food',
              type: FinanceTransactionType.expense,
              amountMinorUnits: 1250,
              date: DateTime(2026, 11, 12),
            ),
          ),
        );
        await _save(
          repository.saveTransaction(
            FinanceTransaction(
              id: 'income',
              accountId: 'cash',
              categoryId: 'food',
              type: FinanceTransactionType.income,
              amountMinorUnits: 500,
              date: DateTime(2026, 11, 13),
            ),
          ),
        );

        final restored = SecureFinanceRepository(
          userId: 'user-1',
          store: store,
        );
        final data = await _load(restored);

        expect(data.transactions, hasLength(2));
        expect(data.accountBalanceMinorUnits('cash'), 9250);
        expect(data.totalBalanceMinorUnits, 9250);
        expect(
          (await _load(
            SecureFinanceRepository(userId: 'user-2', store: store),
          )).accounts,
          isEmpty,
        );
      },
    );

    test(
      'prevents duplicate categories and deleting referenced records',
      () async {
        await _save(
          repository.saveAccount(
            const FinanceAccount(
              id: 'cash',
              name: 'Cash',
              type: FinanceAccountType.cash,
              initialBalanceMinorUnits: 0,
            ),
          ),
        );
        await _save(
          repository.saveCategory(
            const FinanceCategory(id: 'food', name: 'Food', description: ''),
          ),
        );

        final duplicate = await repository.saveCategory(
          const FinanceCategory(
            id: 'food-copy',
            name: ' food ',
            description: '',
          ),
        );
        expect(
          duplicate.fold((failure) => failure, (_) => null),
          FinanceFailure.duplicateCategory,
        );

        await _save(
          repository.saveTransaction(
            FinanceTransaction(
              id: 'expense',
              accountId: 'cash',
              categoryId: 'food',
              type: FinanceTransactionType.expense,
              amountMinorUnits: 100,
              date: DateTime(2026, 11, 15),
            ),
          ),
        );

        final accountDelete = await repository.deleteAccount('cash');
        final categoryDelete = await repository.deleteCategory('food');
        expect(
          accountDelete.fold((failure) => failure, (_) => null),
          FinanceFailure.accountInUse,
        );
        expect(
          categoryDelete.fold((failure) => failure, (_) => null),
          FinanceFailure.categoryInUse,
        );

        await _save(repository.deleteTransaction('expense'));
        expect((await repository.deleteAccount('cash')).isRight(), isTrue);
        expect((await repository.deleteCategory('food')).isRight(), isTrue);
      },
    );

    test('prevents duplicate and in-use budgets', () async {
      await _save(
        repository.saveCategory(
          const FinanceCategory(id: 'food', name: 'Food', description: ''),
        ),
      );
      const budget = FinanceBudget(
        id: 'monthly-food',
        categoryId: 'food',
        limitMinorUnits: 10000,
        period: FinanceBudgetPeriod.monthly,
      );
      await _save(repository.saveBudget(budget));

      final duplicate = await repository.saveBudget(
        const FinanceBudget(
          id: 'another-monthly-food',
          categoryId: 'food',
          limitMinorUnits: 20000,
          period: FinanceBudgetPeriod.monthly,
        ),
      );
      expect(
        duplicate.fold((failure) => failure, (_) => null),
        FinanceFailure.duplicateBudget,
      );

      await _save(
        repository.saveAccount(
          const FinanceAccount(
            id: 'cash',
            name: 'Cash',
            type: FinanceAccountType.cash,
            initialBalanceMinorUnits: 0,
          ),
        ),
      );
      await _save(
        repository.saveTransaction(
          FinanceTransaction(
            id: 'expense',
            accountId: 'cash',
            categoryId: 'food',
            type: FinanceTransactionType.expense,
            amountMinorUnits: 500,
            date: DateTime.now(),
          ),
        ),
      );

      final blockedDelete = await repository.deleteBudget(budget.id);
      expect(
        blockedDelete.fold((failure) => failure, (_) => null),
        FinanceFailure.budgetInUse,
      );
      await _save(repository.deleteTransaction('expense'));
      expect((await repository.deleteBudget(budget.id)).isRight(), isTrue);
    });

    test(
      'rejects transactions whose account or category is unavailable',
      () async {
        final repository = SecureFinanceRepository(
          userId: 'user-1',
          store: store,
        );
        final transaction = FinanceTransaction(
          id: 'a0f4e3e1-9c2a-4daf-a3b6-ae0c47e13f85',
          accountId: 'missing-account',
          categoryId: 'missing-category',
          type: FinanceTransactionType.expense,
          amountMinorUnits: 100,
          date: DateTime.utc(2026, 12, 1),
        );

        final result = await repository.saveTransaction(transaction);

        expect(
          result.fold((failure) => failure, (_) => null),
          FinanceFailure.invalidTransactionReferences,
        );
        expect(
          (await repository.load()).fold(
            (failure) => fail('Unexpected repository failure: $failure'),
            (snapshot) => snapshot.transactions,
          ),
          isEmpty,
        );
      },
    );

    test('serializes concurrent writes without losing records', () async {
      await Future.wait([
        repository.saveCategory(
          const FinanceCategory(id: 'food', name: 'Food', description: ''),
        ),
        repository.saveCategory(
          const FinanceCategory(id: 'travel', name: 'Travel', description: ''),
        ),
      ]);

      expect((await _load(repository)).categories, hasLength(2));
    });

    test(
      'refuses to load corrupt saved data instead of resetting it',
      () async {
        store.values['optio_finance_v1_user-1'] = '{bad json';

        final result = await repository.load();

        expect(
          result.fold((failure) => failure, (_) => null),
          FinanceFailure.invalidStoredData,
        );
        expect(store.values['optio_finance_v1_user-1'], '{bad json');
      },
    );

    test('migrates legacy IDs while preserving their relationships', () async {
      store.values['optio_finance_v1_user-1'] = jsonEncode({
        'schemaVersion': 1,
        'accounts': [
          {
            'id': 'legacy-account',
            'name': 'Cash',
            'type': 'cash',
            'initialBalanceMinorUnits': 0,
          },
        ],
        'categories': [
          {'id': 'legacy-category', 'name': 'Food', 'description': ''},
        ],
        'transactions': [
          {
            'id': 'legacy-transaction',
            'accountId': 'legacy-account',
            'categoryId': 'legacy-category',
            'type': 'expense',
            'amountMinorUnits': 100,
            'date': '2026-01-01T00:00:00.000',
            'description': '',
          },
        ],
        'budgets': [
          {
            'id': 'legacy-budget',
            'categoryId': 'legacy-category',
            'limitMinorUnits': 1000,
            'period': 'monthly',
          },
        ],
      });

      final result = await repository.loadCacheState();
      final state = result.fold(
        (failure) => fail('Unexpected cache failure: $failure'),
        (value) => value,
      );

      expect(state.baseline, isNull);
      expect(isFinanceId(state.snapshot.accounts.single.id), isTrue);
      expect(isFinanceId(state.snapshot.categories.single.id), isTrue);
      expect(isFinanceId(state.snapshot.transactions.single.id), isTrue);
      expect(isFinanceId(state.snapshot.budgets.single.id), isTrue);
      expect(
        state.snapshot.transactions.single.accountId,
        state.snapshot.accounts.single.id,
      );
      expect(
        state.snapshot.transactions.single.categoryId,
        state.snapshot.categories.single.id,
      );
      expect(
        state.snapshot.budgets.single.categoryId,
        state.snapshot.categories.single.id,
      );
    });

    test(
      'repairs stale references in the current cache format when unique',
      () async {
        const accountId = 'c0d4ab59-cdce-4b79-9a75-2f96e37814e2';
        const categoryId = '687fad1a-0f7d-471c-b386-9a7d27b69f83';
        final snapshot = FinanceSnapshot(
          accounts: const [
            FinanceAccount(
              id: accountId,
              name: 'Cash',
              type: FinanceAccountType.cash,
              initialBalanceMinorUnits: 0,
            ),
          ],
          categories: const [
            FinanceCategory(id: categoryId, name: 'Food', description: ''),
          ],
          transactions: [
            FinanceTransaction(
              id: 'a0f4e3e1-9c2a-4daf-a3b6-ae0c47e13f85',
              accountId: 'legacy-account',
              categoryId: 'legacy-category',
              type: FinanceTransactionType.expense,
              amountMinorUnits: 100,
              date: DateTime.utc(2026, 12, 1),
            ),
          ],
          budgets: const [
            FinanceBudget(
              id: 'f8a916a0-e791-405d-837c-4c73310a64c4',
              categoryId: 'legacy-category',
              limitMinorUnits: 1000,
              period: FinanceBudgetPeriod.monthly,
            ),
          ],
        );
        store.values['optio_finance_v1_user-1'] = jsonEncode({
          'schemaVersion': 2,
          'snapshot': snapshot.toJson(),
          'baseline': snapshot.toJson(),
        });
        final backendRepository = SecureFinanceRepository(
          userId: 'user-1',
          store: store,
          normalizeLegacyIdsForBackend: true,
        );

        final result = await backendRepository.loadCacheState();
        final state = result.fold(
          (failure) => fail('Unexpected cache failure: $failure'),
          (value) => value,
        );

        expect(state.baseline, isNull);
        expect(state.snapshot.transactions.single.accountId, accountId);
        expect(state.snapshot.transactions.single.categoryId, categoryId);
        expect(state.snapshot.budgets.single.categoryId, categoryId);
      },
    );
  });

  test('budget summary counts only current-period expenses', () {
    final budget = const FinanceBudget(
      id: 'monthly-food',
      categoryId: 'food',
      limitMinorUnits: 10000,
      period: FinanceBudgetPeriod.monthly,
    );
    final snapshot = FinanceSnapshot(
      categories: const [
        FinanceCategory(id: 'food', name: 'Food', description: ''),
      ],
      transactions: [
        FinanceTransaction(
          id: 'current-expense',
          accountId: 'cash',
          categoryId: 'food',
          type: FinanceTransactionType.expense,
          amountMinorUnits: 6500,
          date: DateTime(2026, 11, 10),
        ),
        FinanceTransaction(
          id: 'current-income',
          accountId: 'cash',
          categoryId: 'food',
          type: FinanceTransactionType.income,
          amountMinorUnits: 2000,
          date: DateTime(2026, 11, 11),
        ),
        FinanceTransaction(
          id: 'prior-month-expense',
          accountId: 'cash',
          categoryId: 'food',
          type: FinanceTransactionType.expense,
          amountMinorUnits: 5000,
          date: DateTime(2026, 10, 31),
        ),
      ],
    );

    final summary = FinanceBudgetSummary.calculate(
      snapshot,
      budget,
      DateTime(2026, 11, 20),
    );

    expect(summary.spentMinorUnits, 6500);
    expect(summary.remainingMinorUnits, 3500);
    expect(summary.progress, 0.65);
    expect(summary.isOverLimit, isFalse);
  });

  test('snapshot rejects unsupported schema versions', () {
    expect(
      () => FinanceSnapshot.fromStoredJson({'schemaVersion': 2}),
      throwsFormatException,
    );
  });
}

Future<FinanceSnapshot> _save(
  Future<FinanceResult<FinanceSnapshot>> result,
) async {
  return (await result).fold(
    (failure) => fail('Unexpected repository failure: $failure'),
    (snapshot) => snapshot,
  );
}

Future<FinanceSnapshot> _load(FinanceRepository repository) async {
  return (await repository.load()).fold(
    (failure) => fail('Unexpected repository failure: $failure'),
    (snapshot) => snapshot,
  );
}

class _MemoryFinanceStore implements FinanceKeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}
