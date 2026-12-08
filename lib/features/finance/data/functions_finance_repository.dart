import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:http/http.dart' as http;

import '../domain/finance_id.dart';
import '../domain/finance_models.dart';
import '../domain/finance_repository.dart';
import 'secure_finance_repository.dart';

const _maxCacheSyncAttempts = 3;

class FunctionsFinanceRepository implements FinanceRepository {
  FunctionsFinanceRepository({
    required SecureFinanceRepository cache,
    required FunctionsFinanceApi api,
    bool synchronizeLegacyCache = false,
  }) : _cache = cache,
       _api = api,
       _synchronizeLegacyCache = synchronizeLegacyCache;

  final SecureFinanceRepository _cache;
  final FunctionsFinanceApi _api;
  final bool _synchronizeLegacyCache;
  Future<void>? _cachePreparation;
  bool _isCachePrepared = false;

  Future<bool> hasPendingChanges() async {
    final result = await _cache.loadCacheState();
    return result.fold((_) => false, _hasPendingChanges);
  }

  Future<FinanceResult<FinanceCacheState>> loadCachedState() async {
    try {
      return Right(await _readCacheState());
    } on _FunctionsFailure catch (error) {
      return Left(error.failure);
    }
  }

  @override
  Future<FinanceResult<FinanceSnapshot>> load() async {
    try {
      await _prepareCache();
      return Right(await _loadAndCacheRemoteSnapshot());
    } on _FunctionsFailure catch (error) {
      return Left(error.failure);
    } on http.ClientException {
      return const Left(FinanceFailure.backendUnavailable);
    } on TimeoutException {
      return const Left(FinanceFailure.backendUnavailable);
    } on FormatException {
      return const Left(FinanceFailure.syncRejected);
    }
  }

  @override
  Future<FinanceResult<FinanceSnapshot>> saveAccount(FinanceAccount account) =>
      account.name.trim().isEmpty ||
          account.initialBalanceMinorUnits < 0 ||
          (account.type == FinanceAccountType.bank &&
              (account.bankName?.trim().isEmpty ?? true))
      ? Future.value(const Left(FinanceFailure.invalidAccount))
      : _saveRemotely(() => _api.upsertAccount(account));

  @override
  Future<FinanceResult<FinanceSnapshot>> deleteAccount(String accountId) =>
      _saveRemotely(() => _api.delete('finance', 'accounts', accountId));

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

    return _saveRemotely(
      () => _api.upsertCategory(normalized),
      validate: (current) {
        final duplicate = current.categories.any(
          (item) =>
              item.id != normalized.id &&
              item.name.trim().toLowerCase() == normalized.name.toLowerCase(),
        );
        return duplicate ? FinanceFailure.duplicateCategory : null;
      },
    );
  }

  @override
  Future<FinanceResult<FinanceSnapshot>> deleteCategory(String categoryId) =>
      _saveRemotely(() => _api.delete('finance', 'categories', categoryId));

  @override
  Future<FinanceResult<FinanceSnapshot>> saveTransaction(
    FinanceTransaction transaction,
  ) {
    if (transaction.amountMinorUnits <= 0 ||
        transaction.description.trim().length > 120) {
      return Future.value(const Left(FinanceFailure.invalidTransaction));
    }

    return _saveRemotely(
      () => _api.upsertTransaction(transaction),
      validate: (current) {
        final hasAccount = current.accounts.any(
          (account) => account.id == transaction.accountId,
        );
        final hasCategory = current.categories.any(
          (category) => category.id == transaction.categoryId,
        );
        return hasAccount && hasCategory
            ? null
            : FinanceFailure.invalidTransactionReferences;
      },
    );
  }

  @override
  Future<FinanceResult<FinanceSnapshot>> deleteTransaction(
    String transactionId,
  ) => _saveRemotely(
    () => _api.delete('finance', 'transactions', transactionId),
  );

  @override
  Future<FinanceResult<FinanceSnapshot>> saveBudget(FinanceBudget budget) {
    if (budget.limitMinorUnits <= 0) {
      return Future.value(const Left(FinanceFailure.invalidBudget));
    }

    return _saveRemotely(
      () => _api.upsertBudget(budget),
      validate: (current) {
        if (!current.categories.any(
          (category) => category.id == budget.categoryId,
        )) {
          return FinanceFailure.invalidBudget;
        }
        final duplicate = current.budgets.any(
          (item) =>
              item.id != budget.id &&
              item.categoryId == budget.categoryId &&
              item.period == budget.period,
        );
        return duplicate ? FinanceFailure.duplicateBudget : null;
      },
    );
  }

  @override
  Future<FinanceResult<FinanceSnapshot>> deleteBudget(String budgetId) =>
      _saveRemotely(
        () => _api.delete('budgets', 'budgets', budgetId),
        validate: (current) {
          final budgetIndex = current.budgets.indexWhere(
            (item) => item.id == budgetId,
          );
          if (budgetIndex == -1) return null;
          final budget = current.budgets[budgetIndex];
          return current.transactions.any(
                (transaction) =>
                    transaction.categoryId == budget.categoryId &&
                    _isInCurrentPeriod(transaction, budget.period),
              )
              ? FinanceFailure.budgetInUse
              : null;
        },
      );

  Future<FinanceResult<FinanceSnapshot>> _saveRemotely(
    Future<void> Function() operation, {
    FinanceFailure? Function(FinanceSnapshot snapshot)? validate,
  }) async {
    try {
      await _prepareCache();
      if (validate != null) {
        final current = await _api.load();
        final failure = validate(current);
        if (failure != null) return Left(failure);
      }
      await operation();
      return Right(await _loadAndCacheRemoteSnapshot());
    } on _FunctionsFailure catch (error) {
      return Left(error.failure);
    } on http.ClientException {
      return const Left(FinanceFailure.backendUnavailable);
    } on TimeoutException {
      return const Left(FinanceFailure.backendUnavailable);
    } on FormatException {
      return const Left(FinanceFailure.syncRejected);
    }
  }

  Future<void> _prepareCache() async {
    if (_isCachePrepared) return;
    if (!_synchronizeLegacyCache) {
      _isCachePrepared = true;
      return;
    }
    final running = _cachePreparation;
    if (running != null) return running;

    final preparation = _syncPendingCache();
    _cachePreparation = preparation;
    try {
      await preparation;
      _isCachePrepared = true;
    } finally {
      _cachePreparation = null;
    }
  }

  Future<void> _syncPendingCache() async {
    for (var attempt = 0; attempt < _maxCacheSyncAttempts; attempt++) {
      final state = await _readCacheState();
      if (_hasPendingChanges(state)) {
        await _synchronize(state);
      }

      final current = await _readCacheState();
      if (!_hasPendingChanges(current)) return;
    }
    throw const _FunctionsFailure(FinanceFailure.syncPending);
  }

  Future<FinanceSnapshot> _loadAndCacheRemoteSnapshot() async {
    final current = await _readCacheState();
    final snapshot = await _api.load();
    final result = await _cache.storeSyncedState(
      snapshot,
      snapshot,
      expectedSnapshot: current.snapshot,
      expectedBaseline: current.baseline,
    );
    result.fold(
      (failure) {
        if (kDebugMode) {
          debugPrint('Finance cache refresh failed: ${failure.name}');
        }
      },
      (stored) {
        if (!stored && kDebugMode) {
          debugPrint('Finance cache refresh skipped because it changed.');
        }
      },
    );
    return snapshot;
  }

  Future<FinanceCacheState> _readCacheState() async {
    final result = await _cache.loadCacheState();
    return result.fold(
      (failure) => throw _FunctionsFailure(failure),
      (state) => state,
    );
  }

  bool _hasPendingChanges(FinanceCacheState state) => state.baseline == null
      ? !_isEmpty(state.snapshot)
      : state.snapshot != state.baseline;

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

  Future<FinanceSnapshot> _synchronize(FinanceCacheState state) async {
    var expected = state;
    for (var attempt = 0; attempt < _maxCacheSyncAttempts; attempt++) {
      final remote = await _api.load();
      final accountReconciliation = _reconcileAccountIds(expected, remote);
      final reconciled = _reconcileCategoryIds(
        accountReconciliation.state,
        remote,
      );
      final desired = reconciled.baseline == null
          ? _mergeInitial(reconciled.snapshot, remote)
          : _mergeChanges(reconciled.baseline!, reconciled.snapshot, remote);
      await _pushChanges(
        desired,
        remote,
        unresolvedAccountIds: accountReconciliation.unresolvedIds,
      );
      final latestResult = await _cache.loadCacheState();
      final current = latestResult.fold(
        (failure) => throw _FunctionsFailure(failure),
        (latest) => latest,
      );
      if (current.snapshot != expected.snapshot ||
          current.baseline != expected.baseline) {
        expected = current;
        continue;
      }
      final result = await _cache.storeSyncedState(
        desired,
        desired,
        expectedSnapshot: expected.snapshot,
        expectedBaseline: expected.baseline,
      );
      final stored = result.fold(
        (failure) => throw _FunctionsFailure(failure),
        (stored) => stored,
      );
      if (stored) return desired;
      expected = await _readCacheState();
    }
    throw const _FunctionsFailure(FinanceFailure.syncPending);
  }

  Future<void> _pushChanges(
    FinanceSnapshot desired,
    FinanceSnapshot remote, {
    required Set<String> unresolvedAccountIds,
  }) async {
    var hasInvalidIds = false;
    var skippedTransactionIds = 0;
    var skippedTransactionAccounts = 0;
    var skippedTransactionCategories = 0;
    var skippedBudgetIds = 0;
    var skippedBudgetCategories = 0;
    for (final value in desired.accounts) {
      if (!_containsEqual(remote.accounts, value, (item) => item.id)) {
        if (unresolvedAccountIds.contains(value.id)) {
          hasInvalidIds = true;
          continue;
        }
        if (!isFinanceId(value.id)) {
          hasInvalidIds = true;
          continue;
        }
        await _api.upsertAccount(value);
      }
    }
    for (final value in desired.categories) {
      if (!_containsEqual(remote.categories, value, (item) => item.id)) {
        if (!isFinanceId(value.id)) {
          hasInvalidIds = true;
          continue;
        }
        await _api.upsertCategory(value);
      }
    }
    for (final value in desired.transactions) {
      if (!_containsEqual(remote.transactions, value, (item) => item.id)) {
        if (!isFinanceId(value.id)) {
          hasInvalidIds = true;
          skippedTransactionIds++;
          continue;
        }
        if (!isFinanceId(value.accountId)) {
          hasInvalidIds = true;
          skippedTransactionAccounts++;
          continue;
        }
        if (unresolvedAccountIds.contains(value.accountId)) {
          hasInvalidIds = true;
          skippedTransactionAccounts++;
          continue;
        }
        if (!isFinanceId(value.categoryId)) {
          hasInvalidIds = true;
          skippedTransactionCategories++;
          continue;
        }
        await _api.upsertTransaction(value);
      }
    }
    for (final value in desired.budgets) {
      if (!_containsEqual(remote.budgets, value, (item) => item.id)) {
        if (!isFinanceId(value.id)) {
          hasInvalidIds = true;
          skippedBudgetIds++;
          continue;
        }
        if (!isFinanceId(value.categoryId)) {
          hasInvalidIds = true;
          skippedBudgetCategories++;
          continue;
        }
        await _api.upsertBudget(value);
      }
    }

    for (final value in remote.transactions) {
      if (!desired.transactions.any((item) => item.id == value.id)) {
        await _api.delete('finance', 'transactions', value.id);
      }
    }
    for (final value in remote.budgets) {
      if (!desired.budgets.any((item) => item.id == value.id)) {
        await _api.delete('budgets', 'budgets', value.id);
      }
    }
    for (final value in remote.accounts) {
      if (!desired.accounts.any((item) => item.id == value.id)) {
        await _api.delete('finance', 'accounts', value.id);
      }
    }
    for (final value in remote.categories) {
      if (!desired.categories.any((item) => item.id == value.id)) {
        await _api.delete('finance', 'categories', value.id);
      }
    }

    if (kDebugMode) {
      debugPrint(
        'Finance sync writes: desiredAccounts=${desired.accounts.length}, '
        'remoteAccounts=${remote.accounts.length}, '
        'unresolvedAccountIds=${unresolvedAccountIds.length}, '
        'desiredTransactions=${desired.transactions.length}, '
        'remoteTransactions=${remote.transactions.length}, '
        'skippedTransactionIds=$skippedTransactionIds, '
        'skippedTransactionAccounts=$skippedTransactionAccounts, '
        'skippedTransactionCategories=$skippedTransactionCategories, '
        'desiredBudgets=${desired.budgets.length}, remoteBudgets=${remote.budgets.length}, '
        'skippedBudgetIds=$skippedBudgetIds, '
        'skippedBudgetCategories=$skippedBudgetCategories',
      );
    }

    if (hasInvalidIds) {
      throw const _FunctionsFailure(FinanceFailure.syncPending);
    }
  }

  FinanceSnapshot _mergeInitial(FinanceSnapshot local, FinanceSnapshot remote) {
    if (_isEmpty(local)) return remote;
    return _mergeById(remote, local);
  }

  FinanceSnapshot _mergeChanges(
    FinanceSnapshot baseline,
    FinanceSnapshot local,
    FinanceSnapshot remote,
  ) {
    return FinanceSnapshot(
      accounts: _mergeCollection(
        baseline.accounts,
        local.accounts,
        remote.accounts,
        (item) => item.id,
      ),
      categories: _mergeCollection(
        baseline.categories,
        local.categories,
        remote.categories,
        (item) => item.id,
      ),
      transactions: _mergeCollection(
        baseline.transactions,
        local.transactions,
        remote.transactions,
        (item) => item.id,
      ),
      budgets: _mergeCollection(
        baseline.budgets,
        local.budgets,
        remote.budgets,
        (item) => item.id,
      ),
    );
  }

  _FinanceAccountIdReconciliation _reconcileAccountIds(
    FinanceCacheState state,
    FinanceSnapshot remote,
  ) {
    final remoteIds = remote.accounts.map((item) => item.id).toSet();
    final remoteByIdentity = _groupAccountsByIdentity(remote.accounts);
    final snapshotByIdentity = _groupAccountsByIdentity(
      state.snapshot.accounts,
    );
    final baselineByIdentity = _groupAccountsByIdentity(
      state.baseline?.accounts ?? const [],
    );
    final idMap = <String, String>{};
    final unresolvedIds = <String>{};

    for (final entry in snapshotByIdentity.entries) {
      final remoteMatches = remoteByIdentity[entry.key] ?? [];
      final baselineMatches = baselineByIdentity[entry.key] ?? [];
      if (remoteMatches.length == 1 &&
          entry.value.length == 1 &&
          baselineMatches.length <= 1) {
        final remoteId = remoteMatches.single.id;
        final localId = entry.value.single.id;
        if (localId != remoteId && !remoteIds.contains(localId)) {
          idMap[localId] = remoteId;
        }
        if (baselineMatches.length == 1 &&
            baselineMatches.single.id != remoteId &&
            !remoteIds.contains(baselineMatches.single.id)) {
          idMap[baselineMatches.single.id] = remoteId;
        }
      } else if (remoteMatches.isNotEmpty) {
        for (final account in entry.value) {
          if (!remoteIds.contains(account.id)) unresolvedIds.add(account.id);
        }
      }
    }

    for (final entry in baselineByIdentity.entries) {
      if (snapshotByIdentity.containsKey(entry.key)) continue;
      final remoteMatches = remoteByIdentity[entry.key] ?? [];
      if (remoteMatches.length == 1 && entry.value.length == 1) {
        final baselineId = entry.value.single.id;
        final remoteId = remoteMatches.single.id;
        if (baselineId != remoteId && !remoteIds.contains(baselineId)) {
          idMap[baselineId] = remoteId;
        }
      }
    }

    if (kDebugMode) {
      debugPrint(
        'Finance account reconciliation: local=${state.snapshot.accounts.length}, '
        'baseline=${state.baseline?.accounts.length ?? 0}, '
        'remote=${remote.accounts.length}, remapped=${idMap.length}, '
        'unresolved=${unresolvedIds.length}',
      );
    }
    if (idMap.isEmpty) {
      return _FinanceAccountIdReconciliation(state, unresolvedIds);
    }

    FinanceSnapshot remap(FinanceSnapshot snapshot) {
      return snapshot.copyWith(
        accounts: snapshot.accounts
            .map(
              (account) =>
                  account.copyWith(id: idMap[account.id] ?? account.id),
            )
            .toList(),
        transactions: snapshot.transactions
            .map(
              (transaction) => transaction.copyWith(
                accountId:
                    idMap[transaction.accountId] ?? transaction.accountId,
              ),
            )
            .toList(),
      );
    }

    return _FinanceAccountIdReconciliation(
      FinanceCacheState(
        remap(state.snapshot),
        state.baseline == null ? null : remap(state.baseline!),
      ),
      unresolvedIds,
    );
  }

  Map<String, List<FinanceAccount>> _groupAccountsByIdentity(
    List<FinanceAccount> accounts,
  ) {
    final grouped = <String, List<FinanceAccount>>{};
    for (final account in accounts) {
      final identity = jsonEncode([
        account.name.trim(),
        account.type.name,
        account.bankName?.trim(),
      ]);
      grouped.putIfAbsent(identity, () => []).add(account);
    }
    return grouped;
  }

  FinanceCacheState _reconcileCategoryIds(
    FinanceCacheState state,
    FinanceSnapshot remote,
  ) {
    final remoteIds = remote.categories.map((item) => item.id).toSet();
    final remoteByName = <String, List<FinanceCategory>>{};
    for (final category in remote.categories) {
      final key = _categoryNameKey(category.name);
      remoteByName.putIfAbsent(key, () => []).add(category);
    }

    final idMap = <String, String>{};
    var uniqueNameMatches = 0;
    var ambiguousNameMatches = 0;
    void mapMatchingCategories(Iterable<FinanceCategory> categories) {
      for (final category in categories) {
        final matches = remoteByName[_categoryNameKey(category.name)] ?? [];
        if (matches.length == 1) {
          uniqueNameMatches++;
        } else if (matches.length > 1) {
          ambiguousNameMatches++;
        }
        if (remoteIds.contains(category.id) || idMap.containsKey(category.id)) {
          continue;
        }
        if (matches.length == 1) idMap[category.id] = matches.single.id;
      }
    }

    mapMatchingCategories(state.baseline?.categories ?? const []);
    mapMatchingCategories(state.snapshot.categories);
    if (kDebugMode) {
      debugPrint(
        'Finance category reconciliation: local=${state.snapshot.categories.length}, '
        'baseline=${state.baseline?.categories.length ?? 0}, '
        'remote=${remote.categories.length}, uniqueMatches=$uniqueNameMatches, '
        'ambiguousMatches=$ambiguousNameMatches, remapped=${idMap.length}',
      );
    }
    if (idMap.isEmpty) return state;

    FinanceSnapshot remap(FinanceSnapshot snapshot) {
      return snapshot.copyWith(
        categories: snapshot.categories
            .map(
              (category) =>
                  category.copyWith(id: idMap[category.id] ?? category.id),
            )
            .toList(),
        transactions: snapshot.transactions
            .map(
              (transaction) => transaction.copyWith(
                categoryId:
                    idMap[transaction.categoryId] ?? transaction.categoryId,
              ),
            )
            .toList(),
        budgets: snapshot.budgets
            .map(
              (budget) => budget.copyWith(
                categoryId: idMap[budget.categoryId] ?? budget.categoryId,
              ),
            )
            .toList(),
      );
    }

    return FinanceCacheState(
      remap(state.snapshot),
      state.baseline == null ? null : remap(state.baseline!),
    );
  }

  String _categoryNameKey(String name) => name.trim().toLowerCase();

  FinanceSnapshot _mergeById(FinanceSnapshot first, FinanceSnapshot second) {
    return FinanceSnapshot(
      accounts: _mergeLists(first.accounts, second.accounts, (item) => item.id),
      categories: _mergeLists(
        first.categories,
        second.categories,
        (item) => item.id,
      ),
      transactions: _mergeLists(
        first.transactions,
        second.transactions,
        (item) => item.id,
      ),
      budgets: _mergeLists(first.budgets, second.budgets, (item) => item.id),
    );
  }

  List<T> _mergeCollection<T>(
    List<T> baseline,
    List<T> local,
    List<T> remote,
    String Function(T value) idOf,
  ) {
    final baselineById = {for (final item in baseline) idOf(item): item};
    final localById = {for (final item in local) idOf(item): item};
    final remoteById = {for (final item in remote) idOf(item): item};
    final result = <String, T>{};
    for (final id in {
      ...baselineById.keys,
      ...localById.keys,
      ...remoteById.keys,
    }) {
      final localChanged = localById[id] != baselineById[id];
      final selected = localChanged ? localById[id] : remoteById[id];
      if (selected != null) result[id] = selected;
    }
    return result.values.toList();
  }

  List<T> _mergeLists<T>(
    List<T> first,
    List<T> second,
    String Function(T value) idOf,
  ) {
    final result = {for (final item in first) idOf(item): item};
    result.addAll({for (final item in second) idOf(item): item});
    return result.values.toList();
  }

  bool _containsEqual<T>(
    List<T> values,
    T value,
    String Function(T item) idOf,
  ) {
    for (final item in values) {
      if (idOf(item) == idOf(value)) return item == value;
    }
    return false;
  }

  bool _isEmpty(FinanceSnapshot snapshot) =>
      snapshot.accounts.isEmpty &&
      snapshot.categories.isEmpty &&
      snapshot.transactions.isEmpty &&
      snapshot.budgets.isEmpty;
}

class CloudUnavailableFinanceRepository implements FinanceRepository {
  Future<FinanceResult<FinanceSnapshot>> _unavailable() async =>
      const Left(FinanceFailure.backendUnavailable);

  @override
  Future<FinanceResult<FinanceSnapshot>> load() => _unavailable();

  @override
  Future<FinanceResult<FinanceSnapshot>> saveAccount(FinanceAccount account) =>
      _unavailable();

  @override
  Future<FinanceResult<FinanceSnapshot>> deleteAccount(String accountId) =>
      _unavailable();

  @override
  Future<FinanceResult<FinanceSnapshot>> saveCategory(
    FinanceCategory category,
  ) => _unavailable();

  @override
  Future<FinanceResult<FinanceSnapshot>> deleteCategory(String categoryId) =>
      _unavailable();

  @override
  Future<FinanceResult<FinanceSnapshot>> saveTransaction(
    FinanceTransaction transaction,
  ) => _unavailable();

  @override
  Future<FinanceResult<FinanceSnapshot>> deleteTransaction(
    String transactionId,
  ) => _unavailable();

  @override
  Future<FinanceResult<FinanceSnapshot>> saveBudget(FinanceBudget budget) =>
      _unavailable();

  @override
  Future<FinanceResult<FinanceSnapshot>> deleteBudget(String budgetId) =>
      _unavailable();
}

class FunctionsFinanceApi {
  FunctionsFinanceApi({
    required String projectId,
    required Future<String?> Function() getIdToken,
    required http.Client client,
    String region = 'us-east4',
  }) : _financeUrl = Uri.https(
         '$region-$projectId.cloudfunctions.net',
         'financeService',
       ),
       _budgetsUrl = Uri.https(
         '$region-$projectId.cloudfunctions.net',
         'budgetService',
       ),
       _getIdToken = getIdToken,
       _client = client;

  final Uri _financeUrl;
  final Uri _budgetsUrl;
  final Future<String?> Function() _getIdToken;
  final http.Client _client;

  Future<FinanceSnapshot> load() async {
    final values = await Future.wait([
      _request('GET', 'finance', 'accounts'),
      _request('GET', 'finance', 'categories'),
      _request('GET', 'finance', 'transactions'),
      _request('GET', 'budgets', 'budgets'),
    ]);
    return FinanceSnapshot(
      accounts: _list(values[0]).map(_accountFromJson).toList(),
      categories: _list(values[1]).map(_categoryFromJson).toList(),
      transactions: _list(values[2]).map(_transactionFromJson).toList(),
      budgets: _list(values[3]).map(_budgetFromJson).toList(),
    );
  }

  Future<void> upsertAccount(FinanceAccount account) async {
    await _request(
      'POST',
      'finance',
      'accounts',
      body: {
        'id': account.id,
        'name': account.name,
        'type': account.type.name.toUpperCase(),
        'initialBalanceMinor': account.initialBalanceMinorUnits,
        'currencyCode': 'USD',
        'bankName': account.bankName,
      },
    );
  }

  Future<void> upsertCategory(FinanceCategory category) async {
    await _request(
      'POST',
      'finance',
      'categories',
      body: {
        'id': category.id,
        'name': category.name,
        'description': category.description,
        'type': 'BOTH',
      },
    );
  }

  Future<void> upsertTransaction(FinanceTransaction transaction) async {
    // ignore: avoid_print
    print('upsertTransaction: $transaction');
    await _request(
      'POST',
      'finance',
      'transactions',
      body: {
        'id': transaction.id,
        'accountId': transaction.accountId,
        'categoryId': transaction.categoryId,
        'type': transaction.type.name.toUpperCase(),
        'amountMinor': transaction.amountMinorUnits,
        'date': transaction.date.toUtc().toIso8601String(),
        'description': transaction.description,
      },
    );
  }

  Future<void> upsertBudget(FinanceBudget budget) async {
    await _request(
      'POST',
      'budgets',
      'budgets',
      body: {
        'id': budget.id,
        'categoryId': budget.categoryId,
        'limitMinor': budget.limitMinorUnits,
        'period': budget.period.name.toUpperCase(),
      },
    );
  }

  Future<void> delete(String service, String collection, String id) async {
    await _request('DELETE', service, '$collection/$id');
  }

  Future<Object?> _request(
    String method,
    String service,
    String path, {
    Map<String, Object?>? body,
  }) async {
    final token = await _getIdToken();
    if (token == null || token.isEmpty) {
      throw const _FunctionsFailure(FinanceFailure.authenticationRequired);
    }

    final base = service == 'finance' ? _financeUrl : _budgetsUrl;
    final uri = base.replace(path: '${base.path}/v1/$path');
    final headers = {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final request = switch (method) {
      'GET' => _client.get(uri, headers: headers),
      'POST' => _client.post(uri, headers: headers, body: jsonEncode(body)),
      'DELETE' => _client.delete(uri, headers: headers),
      _ => throw ArgumentError.value(method, 'method'),
    };
    final response = await request.timeout(const Duration(seconds: 20));
    if (method == 'DELETE' && response.statusCode == 404) return null;
    if (response.statusCode == 404) {
      try {
        final envelope = _object(jsonDecode(response.body));
        final error = _object(envelope['error']);
        final code = error['code'] as String?;
        if (code != null && code != 'NOT_FOUND') {
          throw _FunctionsFailure(
            _mapError(code, service: service, path: path),
          );
        }
      } on FormatException {
        throw const _FunctionsFailure(FinanceFailure.backendUnavailable);
      }
      throw const _FunctionsFailure(FinanceFailure.backendUnavailable);
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const _FunctionsFailure(FinanceFailure.authenticationRequired);
    }
    if (response.statusCode >= 500) {
      throw const _FunctionsFailure(FinanceFailure.backendUnavailable);
    }
    final decoded = jsonDecode(response.body);
    final envelope = _object(decoded);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final error = _object(envelope['error']);
      if (kDebugMode) {
        debugPrint(
          'Finance API rejected $method $service/${path.split('/').first}: '
          'status=${response.statusCode}, code=${error['code'] ?? 'unknown'}',
        );
      }
      throw _FunctionsFailure(
        _mapError(error['code'] as String?, service: service, path: path),
      );
    }
    if (envelope['success'] != true) {
      throw const _FunctionsFailure(FinanceFailure.syncRejected);
    }
    return envelope['data'];
  }

  List<Object?> _list(Object? value) {
    if (value is List<Object?>) return value;
    throw const FormatException('Expected an array from Functions.');
  }

  Map<String, Object?> _object(Object? value) {
    if (value is Map<String, Object?>) return value;
    throw const FormatException('Expected an object from Functions.');
  }

  FinanceAccount _accountFromJson(Object? value) {
    final json = _object(value);
    return FinanceAccount(
      id: json['id']! as String,
      name: json['name']! as String,
      type: _accountType(json['type']! as String),
      initialBalanceMinorUnits: _minorUnits(json['initialBalanceMinor']),
      bankName: json['bankName'] as String?,
    );
  }

  FinanceCategory _categoryFromJson(Object? value) {
    final json = _object(value);
    return FinanceCategory(
      id: json['id']! as String,
      name: json['name']! as String,
      description: json['description'] as String? ?? '',
    );
  }

  FinanceTransaction _transactionFromJson(Object? value) {
    final json = _object(value);
    return FinanceTransaction(
      id: json['id']! as String,
      accountId: json['accountId']! as String,
      categoryId: json['categoryId']! as String,
      type: _transactionType(json['type']! as String),
      amountMinorUnits: _minorUnits(json['amountMinor']),
      date: DateTime.parse(json['date']! as String).toLocal(),
      description: json['description'] as String? ?? '',
    );
  }

  FinanceBudget _budgetFromJson(Object? value) {
    final json = _object(value);
    return FinanceBudget(
      id: json['id']! as String,
      categoryId: json['categoryId']! as String,
      limitMinorUnits: _minorUnits(json['limitMinor']),
      period: _budgetPeriod(json['period']! as String),
    );
  }

  int _minorUnits(Object? value) {
    if (value is int) return value;
    if (value is String) return int.parse(value);
    throw const FormatException('Invalid monetary value from Functions.');
  }

  FinanceAccountType _accountType(String value) => switch (value) {
    'CASH' => FinanceAccountType.cash,
    'BANK' => FinanceAccountType.bank,
    _ => throw const FormatException('Invalid account type from Functions.'),
  };

  FinanceTransactionType _transactionType(String value) => switch (value) {
    'INCOME' => FinanceTransactionType.income,
    'EXPENSE' => FinanceTransactionType.expense,
    _ => throw const FormatException(
      'Invalid transaction type from Functions.',
    ),
  };

  FinanceBudgetPeriod _budgetPeriod(String value) => switch (value) {
    'WEEKLY' => FinanceBudgetPeriod.weekly,
    'MONTHLY' => FinanceBudgetPeriod.monthly,
    'YEARLY' => FinanceBudgetPeriod.yearly,
    _ => throw const FormatException('Invalid budget period from Functions.'),
  };

  FinanceFailure _mapError(
    String? code, {
    required String service,
    required String path,
  }) {
    if ((code == 'ACCOUNT_NOT_FOUND' || code == 'CATEGORY_NOT_FOUND') &&
        path == 'transactions') {
      return FinanceFailure.invalidTransactionReferences;
    }
    if (code == 'CATEGORY_NOT_FOUND' && service == 'budgets') {
      return FinanceFailure.invalidBudget;
    }
    return switch (code) {
      'ACCOUNT_IN_USE' => FinanceFailure.accountInUse,
      'ACCOUNT_HAS_TRANSACTIONS' => FinanceFailure.accountInUse,
      'CATEGORY_IN_USE' => FinanceFailure.categoryInUse,
      'BUDGET_IN_USE' => FinanceFailure.budgetInUse,
      'DUPLICATE_CATEGORY' ||
      'CATEGORY_EXISTS' => FinanceFailure.duplicateCategory,
      'DUPLICATE_BUDGET' || 'BUDGET_EXISTS' => FinanceFailure.duplicateBudget,
      'CATEGORY_TYPE_MISMATCH' => FinanceFailure.invalidTransaction,
      _ => FinanceFailure.syncRejected,
    };
  }
}

class _FinanceAccountIdReconciliation {
  const _FinanceAccountIdReconciliation(this.state, this.unresolvedIds);

  final FinanceCacheState state;
  final Set<String> unresolvedIds;
}

class _FunctionsFailure implements Exception {
  const _FunctionsFailure(this.failure);

  final FinanceFailure failure;
}
