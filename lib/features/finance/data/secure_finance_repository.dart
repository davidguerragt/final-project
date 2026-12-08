import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fpdart/fpdart.dart';

import '../domain/finance_id.dart';
import '../domain/finance_models.dart';
import '../domain/finance_repository.dart';

abstract interface class FinanceKeyValueStore {
  Future<String?> read(String key);

  Future<void> write(String key, String value);
}

class FlutterSecureFinanceKeyValueStore implements FinanceKeyValueStore {
  FlutterSecureFinanceKeyValueStore(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);
}

class SecureFinanceRepository implements FinanceRepository {
  SecureFinanceRepository({
    required String userId,
    required FinanceKeyValueStore store,
    this.normalizeLegacyIdsForBackend = false,
  }) : _key = 'optio_finance_v1_$userId',
       _store = store;

  final String _key;
  final FinanceKeyValueStore _store;
  final bool normalizeLegacyIdsForBackend;
  Future<void> _writeTail = Future<void>.value();

  Future<FinanceResult<FinanceCacheState>> loadCacheState() async {
    try {
      return Right(await _readCacheState());
    } on PlatformException {
      return const Left(FinanceFailure.storageUnavailable);
    } on FormatException {
      return const Left(FinanceFailure.invalidStoredData);
    } on TypeError {
      return const Left(FinanceFailure.invalidStoredData);
    } on ArgumentError {
      return const Left(FinanceFailure.invalidStoredData);
    }
  }

  Future<FinanceResult<bool>> storeSyncedState(
    FinanceSnapshot snapshot,
    FinanceSnapshot baseline, {
    required FinanceSnapshot expectedSnapshot,
    required FinanceSnapshot? expectedBaseline,
  }) async {
    final previousWrite = _writeTail;
    final completed = Completer<void>();
    _writeTail = completed.future;
    await previousWrite;

    try {
      final current = await _readCacheState();
      if (current.snapshot != expectedSnapshot ||
          current.baseline != expectedBaseline) {
        return const Right(false);
      }
      await _writeCacheState(FinanceCacheState(snapshot, baseline));
      return const Right(true);
    } on PlatformException {
      return const Left(FinanceFailure.storageUnavailable);
    } finally {
      completed.complete();
    }
  }

  @override
  Future<FinanceResult<FinanceSnapshot>> load() async {
    final result = await loadCacheState();
    return result.map((state) => state.snapshot);
  }

  @override
  Future<FinanceResult<FinanceSnapshot>> saveAccount(FinanceAccount account) {
    final normalized = account.copyWith(name: account.name.trim());
    if (normalized.name.isEmpty ||
        normalized.initialBalanceMinorUnits < 0 ||
        (normalized.type == FinanceAccountType.bank &&
            (normalized.bankName?.trim().isEmpty ?? true))) {
      return Future.value(const Left(FinanceFailure.invalidAccount));
    }

    return _update((current) {
      final accounts = [
        ...current.accounts.where((item) => item.id != normalized.id),
        normalized,
      ];
      return Right(current.copyWith(accounts: accounts));
    });
  }

  @override
  Future<FinanceResult<FinanceSnapshot>> deleteAccount(String accountId) {
    return _update((current) {
      if (current.transactions.any((item) => item.accountId == accountId)) {
        return const Left(FinanceFailure.accountInUse);
      }

      return Right(
        current.copyWith(
          accounts: current.accounts
              .where((account) => account.id != accountId)
              .toList(),
        ),
      );
    });
  }

  @override
  Future<FinanceResult<FinanceSnapshot>> saveCategory(
    FinanceCategory category,
  ) {
    final normalized = category.copyWith(
      name: category.name.trim(),
      description: category.description.trim(),
    );
    if (normalized.name.isEmpty) {
      return Future.value(const Left(FinanceFailure.invalidCategory));
    }

    return _update((current) {
      final normalizedName = normalized.name.toLowerCase();
      final hasDuplicate = current.categories.any(
        (item) =>
            item.id != normalized.id &&
            item.name.trim().toLowerCase() == normalizedName,
      );
      if (hasDuplicate) return const Left(FinanceFailure.duplicateCategory);

      final categories = [
        ...current.categories.where((item) => item.id != normalized.id),
        normalized,
      ];
      return Right(current.copyWith(categories: categories));
    });
  }

  @override
  Future<FinanceResult<FinanceSnapshot>> deleteCategory(String categoryId) {
    return _update((current) {
      final isInUse = current.transactions.any(
        (item) => item.categoryId == categoryId,
      );
      final hasBudget = current.budgets.any(
        (item) => item.categoryId == categoryId,
      );
      if (isInUse || hasBudget) {
        return const Left(FinanceFailure.categoryInUse);
      }

      return Right(
        current.copyWith(
          categories: current.categories
              .where((category) => category.id != categoryId)
              .toList(),
        ),
      );
    });
  }

  @override
  Future<FinanceResult<FinanceSnapshot>> saveTransaction(
    FinanceTransaction transaction,
  ) {
    if (transaction.amountMinorUnits <= 0 ||
        transaction.description.trim().length > 120) {
      return Future.value(const Left(FinanceFailure.invalidTransaction));
    }

    return _update((current) {
      final hasAccount = current.accounts.any(
        (item) => item.id == transaction.accountId,
      );
      final hasCategory = current.categories.any(
        (item) => item.id == transaction.categoryId,
      );
      if (!hasAccount || !hasCategory) {
        return const Left(FinanceFailure.invalidTransactionReferences);
      }

      final transactions = [
        ...current.transactions.where((item) => item.id != transaction.id),
        transaction,
      ];
      return Right(current.copyWith(transactions: transactions));
    });
  }

  @override
  Future<FinanceResult<FinanceSnapshot>> deleteTransaction(
    String transactionId,
  ) {
    return _update((current) {
      return Right(
        current.copyWith(
          transactions: current.transactions
              .where((transaction) => transaction.id != transactionId)
              .toList(),
        ),
      );
    });
  }

  @override
  Future<FinanceResult<FinanceSnapshot>> saveBudget(FinanceBudget budget) {
    if (budget.limitMinorUnits <= 0) {
      return Future.value(const Left(FinanceFailure.invalidBudget));
    }

    return _update((current) {
      if (!current.categories.any((item) => item.id == budget.categoryId)) {
        return const Left(FinanceFailure.invalidBudget);
      }

      final duplicate = current.budgets.any(
        (item) =>
            item.id != budget.id &&
            item.categoryId == budget.categoryId &&
            item.period == budget.period,
      );
      if (duplicate) return const Left(FinanceFailure.duplicateBudget);

      final budgets = [
        ...current.budgets.where((item) => item.id != budget.id),
        budget,
      ];
      return Right(current.copyWith(budgets: budgets));
    });
  }

  @override
  Future<FinanceResult<FinanceSnapshot>> deleteBudget(String budgetId) {
    return _update((current) {
      final budgetIndex = current.budgets.indexWhere(
        (item) => item.id == budgetId,
      );
      final budget = budgetIndex == -1 ? null : current.budgets[budgetIndex];
      if (budget != null &&
          current.transactions.any(
            (transaction) =>
                transaction.categoryId == budget.categoryId &&
                _isInCurrentPeriod(transaction, budget.period),
          )) {
        return const Left(FinanceFailure.budgetInUse);
      }

      return Right(
        current.copyWith(
          budgets: current.budgets
              .where((item) => item.id != budgetId)
              .toList(),
        ),
      );
    });
  }

  Future<FinanceResult<FinanceSnapshot>> _update(
    FinanceResult<FinanceSnapshot> Function(FinanceSnapshot current) update,
  ) async {
    final previousWrite = _writeTail;
    final completed = Completer<void>();
    _writeTail = completed.future;
    await previousWrite;

    try {
      final currentResult = await load();
      return await currentResult.fold((failure) async => Left(failure), (
        current,
      ) async {
        final updatedResult = update(current);
        return updatedResult.fold((failure) async => Left(failure), (
          updated,
        ) async {
          try {
            final state = await _readCacheState();
            await _writeCacheState(state.copyWith(snapshot: updated));
            return Right(updated);
          } on PlatformException {
            return const Left(FinanceFailure.storageUnavailable);
          }
        });
      });
    } finally {
      completed.complete();
    }
  }

  Future<FinanceCacheState> _readCacheState() async {
    final raw = await _store.read(_key);
    if (raw == null) {
      return const FinanceCacheState(FinanceSnapshot.empty, null);
    }

    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Invalid finance cache.');
    }

    if (decoded['schemaVersion'] == 1) {
      final legacy = FinanceSnapshot.fromStoredJson(decoded);
      final migrated = _migrateLegacyIds(legacy);
      final state = FinanceCacheState(migrated, null);
      await _writeCacheState(state);
      return state;
    }

    if (decoded['schemaVersion'] != 2 ||
        decoded['snapshot'] is! Map<String, Object?>) {
      throw const FormatException('Unsupported finance cache version.');
    }

    final snapshot = FinanceSnapshot.fromStoredJson(
      decoded['snapshot']! as Map<String, Object?>,
    );
    final baselineJson = decoded['baseline'];
    final baseline = baselineJson == null
        ? null
        : baselineJson is Map<String, Object?>
        ? FinanceSnapshot.fromStoredJson(baselineJson)
        : throw const FormatException('Invalid finance sync baseline.');
    if (normalizeLegacyIdsForBackend &&
        (_hasInvalidEntityIds(snapshot) ||
            (baseline != null && _hasInvalidEntityIds(baseline)) ||
            _hasUnambiguousLegacyReferences(snapshot))) {
      final migrated = _repairUnambiguousLegacyReferences(
        _migrateLegacyIds(snapshot),
      );
      final state = FinanceCacheState(migrated, null);
      await _writeCacheState(state);
      return state;
    }
    return FinanceCacheState(snapshot, baseline);
  }

  Future<void> _writeCacheState(FinanceCacheState state) {
    return _store.write(
      _key,
      jsonEncode({
        'schemaVersion': 2,
        'snapshot': state.snapshot.toJson(),
        'baseline': state.baseline?.toJson(),
      }),
    );
  }

  FinanceSnapshot _migrateLegacyIds(FinanceSnapshot snapshot) {
    String normalize(String value) =>
        isFinanceId(value) ? value : newFinanceId();

    final accountIds = {
      for (final item in snapshot.accounts) item.id: normalize(item.id),
    };
    final categoryIds = {
      for (final item in snapshot.categories) item.id: normalize(item.id),
    };

    return snapshot.copyWith(
      accounts: snapshot.accounts
          .map((item) => item.copyWith(id: accountIds[item.id]!))
          .toList(),
      categories: snapshot.categories
          .map((item) => item.copyWith(id: categoryIds[item.id]!))
          .toList(),
      transactions: snapshot.transactions
          .map(
            (item) => item.copyWith(
              id: normalize(item.id),
              accountId: accountIds[item.accountId] ?? item.accountId,
              categoryId: categoryIds[item.categoryId] ?? item.categoryId,
            ),
          )
          .toList(),
      budgets: snapshot.budgets
          .map(
            (item) => item.copyWith(
              id: normalize(item.id),
              categoryId: categoryIds[item.categoryId] ?? item.categoryId,
            ),
          )
          .toList(),
    );
  }

  bool _hasInvalidEntityIds(FinanceSnapshot snapshot) {
    return snapshot.accounts.any((item) => !isFinanceId(item.id)) ||
        snapshot.categories.any((item) => !isFinanceId(item.id)) ||
        snapshot.transactions.any((item) => !isFinanceId(item.id)) ||
        snapshot.budgets.any((item) => !isFinanceId(item.id));
  }

  bool _hasUnambiguousLegacyReferences(FinanceSnapshot snapshot) {
    final hasOneAccount = snapshot.accounts.length == 1;
    final hasOneCategory = snapshot.categories.length == 1;
    return snapshot.transactions.any(
          (item) =>
              (!isFinanceId(item.accountId) && hasOneAccount) ||
              (!isFinanceId(item.categoryId) && hasOneCategory),
        ) ||
        snapshot.budgets.any(
          (item) => !isFinanceId(item.categoryId) && hasOneCategory,
        );
  }

  FinanceSnapshot _repairUnambiguousLegacyReferences(FinanceSnapshot snapshot) {
    final accounts = snapshot.accounts
        .where((item) => isFinanceId(item.id))
        .toList();
    final categories = snapshot.categories
        .where((item) => isFinanceId(item.id))
        .toList();
    final accountId = accounts.length == 1 ? accounts.single.id : null;
    final categoryId = categories.length == 1 ? categories.single.id : null;

    return snapshot.copyWith(
      transactions: snapshot.transactions
          .map(
            (item) => item.copyWith(
              accountId: !isFinanceId(item.accountId) && accountId != null
                  ? accountId
                  : item.accountId,
              categoryId: !isFinanceId(item.categoryId) && categoryId != null
                  ? categoryId
                  : item.categoryId,
            ),
          )
          .toList(),
      budgets: snapshot.budgets
          .map(
            (item) => item.copyWith(
              categoryId: !isFinanceId(item.categoryId) && categoryId != null
                  ? categoryId
                  : item.categoryId,
            ),
          )
          .toList(),
    );
  }

  bool _isInCurrentPeriod(
    FinanceTransaction transaction,
    FinanceBudgetPeriod period,
  ) {
    final start = budgetPeriodStart(period, DateTime.now());
    final end = switch (period) {
      FinanceBudgetPeriod.weekly => start.add(const Duration(days: 7)),
      FinanceBudgetPeriod.monthly => DateTime(start.year, start.month + 1),
      FinanceBudgetPeriod.yearly => DateTime(start.year + 1),
    };
    return !transaction.date.isBefore(start) && transaction.date.isBefore(end);
  }
}

class FinanceCacheState {
  const FinanceCacheState(this.snapshot, this.baseline);

  final FinanceSnapshot snapshot;
  final FinanceSnapshot? baseline;

  FinanceCacheState copyWith({
    FinanceSnapshot? snapshot,
    FinanceSnapshot? baseline,
  }) {
    return FinanceCacheState(
      snapshot ?? this.snapshot,
      baseline ?? this.baseline,
    );
  }
}
