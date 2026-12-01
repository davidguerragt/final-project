import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fpdart/fpdart.dart';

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
  }) : _key = 'optio_finance_v1_$userId',
       _store = store;

  final String _key;
  final FinanceKeyValueStore _store;
  Future<void> _writeTail = Future<void>.value();

  @override
  Future<FinanceResult<FinanceSnapshot>> load() async {
    try {
      final raw = await _store.read(_key);
      if (raw == null) return Right(FinanceSnapshot.empty);

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) {
        return const Left(FinanceFailure.invalidStoredData);
      }

      return Right(FinanceSnapshot.fromStoredJson(decoded));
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
        return const Left(FinanceFailure.invalidTransaction);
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
            await _store.write(_key, jsonEncode(updated.toJson()));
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
