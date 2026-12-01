import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/presentation/providers/auth_providers.dart';
import '../data/secure_finance_repository.dart';
import '../domain/finance_models.dart';
import '../domain/finance_repository.dart';

part 'finance_providers.g.dart';

@riverpod
FinanceKeyValueStore financeKeyValueStore(Ref ref) {
  return FlutterSecureFinanceKeyValueStore(const FlutterSecureStorage());
}

@riverpod
FinanceRepository financeRepository(Ref ref) {
  final authState = ref.watch(authStateProvider);
  final user = authState.value ?? ref.watch(authRepositoryProvider).currentUser;
  if (user == null) {
    throw StateError('Finance data requires an authenticated user.');
  }

  return SecureFinanceRepository(
    userId: user.id,
    store: ref.watch(financeKeyValueStoreProvider),
  );
}

@riverpod
Future<FinanceSnapshot> financeSnapshot(Ref ref) async {
  final result = await ref.watch(financeRepositoryProvider).load();
  return result.fold(
    (failure) => throw FinanceLoadException(failure),
    (snapshot) => snapshot,
  );
}

class FinanceLoadException implements Exception {
  const FinanceLoadException(this.failure);

  final FinanceFailure failure;
}

@riverpod
class FinanceController extends _$FinanceController {
  @override
  bool build() => false;

  Future<FinanceFailure?> saveAccount(FinanceAccount account) {
    return _run(() => ref.read(financeRepositoryProvider).saveAccount(account));
  }

  Future<FinanceFailure?> deleteAccount(String accountId) {
    return _run(
      () => ref.read(financeRepositoryProvider).deleteAccount(accountId),
    );
  }

  Future<FinanceFailure?> saveCategory(FinanceCategory category) {
    return _run(
      () => ref.read(financeRepositoryProvider).saveCategory(category),
    );
  }

  Future<FinanceFailure?> deleteCategory(String categoryId) {
    return _run(
      () => ref.read(financeRepositoryProvider).deleteCategory(categoryId),
    );
  }

  Future<FinanceFailure?> saveTransaction(FinanceTransaction transaction) {
    return _run(
      () => ref.read(financeRepositoryProvider).saveTransaction(transaction),
    );
  }

  Future<FinanceFailure?> deleteTransaction(String transactionId) {
    return _run(
      () =>
          ref.read(financeRepositoryProvider).deleteTransaction(transactionId),
    );
  }

  Future<FinanceFailure?> saveBudget(FinanceBudget budget) {
    return _run(() => ref.read(financeRepositoryProvider).saveBudget(budget));
  }

  Future<FinanceFailure?> deleteBudget(String budgetId) {
    return _run(
      () => ref.read(financeRepositoryProvider).deleteBudget(budgetId),
    );
  }

  Future<FinanceFailure?> _run(
    Future<FinanceResult<FinanceSnapshot>> Function() operation,
  ) async {
    state = true;
    try {
      final result = await operation();
      return result.fold((failure) => failure, (_) {
        ref.invalidate(financeSnapshotProvider);
        return null;
      });
    } finally {
      state = false;
    }
  }
}
