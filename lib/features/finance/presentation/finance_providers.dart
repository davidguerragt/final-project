import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/firebase/firebase_bootstrap.dart';
import '../../auth/presentation/providers/auth_providers.dart';
import '../data/functions_finance_repository.dart';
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

  final useBackend = FirebaseBootstrap.isInitialized;
  if (!useBackend) return CloudUnavailableFinanceRepository();

  final cache = SecureFinanceRepository(
    userId: user.id,
    store: ref.watch(financeKeyValueStoreProvider),
    normalizeLegacyIdsForBackend: true,
  );

  final client = http.Client();
  ref.onDispose(client.close);
  final api = FunctionsFinanceApi(
    projectId: Firebase.app().options.projectId,
    getIdToken: () async => FirebaseAuth.instance.currentUser?.getIdToken(),
    client: client,
  );
  return FunctionsFinanceRepository(cache: cache, api: api);
}

@riverpod
Future<bool> financeSyncPending(Ref ref) async {
  final repository = ref.watch(financeRepositoryProvider);
  if (repository is! FunctionsFinanceRepository) return false;
  return repository.hasPendingChanges();
}

@riverpod
class FinanceSnapshotLoader extends _$FinanceSnapshotLoader {
  int _buildGeneration = 0;

  @override
  Future<FinanceSnapshot> build() async {
    final repository = ref.watch(financeRepositoryProvider);
    final generation = ++_buildGeneration;
    var disposed = false;
    ref.onDispose(() => disposed = true);

    if (repository is FunctionsFinanceRepository) {
      final cachedResult = await repository.loadCachedState();
      final cached = cachedResult.fold<FinanceCacheState?>(
        (_) => null,
        (state) => state,
      );
      if (cached != null &&
          (cached.baseline != null || _hasFinanceData(cached.snapshot))) {
        unawaited(
          Future<void>.delayed(Duration.zero).then((_) async {
            if (disposed || generation != _buildGeneration) return;
            ref.read(financeSnapshotRefreshProvider.notifier).start();
            await _refreshInBackground(repository, generation, () => disposed);
          }),
        );
        return cached.snapshot;
      }
    }

    final result = await repository.load();
    ref.invalidate(financeSyncPendingProvider);
    return result.fold(
      (failure) => throw FinanceLoadException(failure),
      (snapshot) => snapshot,
    );
  }

  Future<void> _refreshInBackground(
    FunctionsFinanceRepository repository,
    int generation,
    bool Function() isDisposed,
  ) async {
    try {
      final result = await repository.load();
      if (isDisposed() || generation != _buildGeneration) return;

      ref.invalidate(financeSyncPendingProvider);
      result.fold(
        (failure) =>
            ref.read(financeSnapshotRefreshProvider.notifier).fail(failure),
        (snapshot) {
          state = AsyncData(snapshot);
          ref.read(financeSnapshotRefreshProvider.notifier).complete();
        },
      );
    } finally {
      if (!isDisposed() &&
          generation == _buildGeneration &&
          ref.read(financeSnapshotRefreshProvider).isRefreshing) {
        ref
            .read(financeSnapshotRefreshProvider.notifier)
            .fail(FinanceFailure.syncRejected);
      }
    }
  }
}

final financeSnapshotProvider = financeSnapshotLoaderProvider;

@riverpod
class FinanceSnapshotRefresh extends _$FinanceSnapshotRefresh {
  @override
  FinanceSnapshotRefreshStatus build() => const FinanceSnapshotRefreshStatus();

  void start() {
    state = const FinanceSnapshotRefreshStatus(isRefreshing: true);
  }

  void complete() {
    state = const FinanceSnapshotRefreshStatus();
  }

  void fail(FinanceFailure failure) {
    state = FinanceSnapshotRefreshStatus(failure: failure);
  }
}

class FinanceSnapshotRefreshStatus {
  const FinanceSnapshotRefreshStatus({this.isRefreshing = false, this.failure});

  final bool isRefreshing;
  final FinanceFailure? failure;
}

class FinanceLoadException implements Exception {
  const FinanceLoadException(this.failure);

  final FinanceFailure failure;
}

bool _hasFinanceData(FinanceSnapshot snapshot) =>
    snapshot.accounts.isNotEmpty ||
    snapshot.categories.isNotEmpty ||
    snapshot.transactions.isNotEmpty ||
    snapshot.budgets.isNotEmpty;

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
      ref.invalidate(financeSyncPendingProvider);
      return result.fold(
        (failure) {
          if (failure == FinanceFailure.syncPending ||
              failure == FinanceFailure.syncRejected ||
              failure == FinanceFailure.authenticationRequired ||
              failure == FinanceFailure.invalidTransactionReferences) {
            ref.invalidate(financeSnapshotProvider);
          }
          return failure;
        },
        (_) {
          ref.invalidate(financeSnapshotProvider);
          return null;
        },
      );
    } finally {
      state = false;
    }
  }
}
