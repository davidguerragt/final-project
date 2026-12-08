import 'dart:convert';

import 'package:final_project/features/finance/data/functions_finance_repository.dart';
import 'package:final_project/features/finance/data/secure_finance_repository.dart';
import 'package:final_project/features/finance/domain/finance_models.dart';
import 'package:final_project/features/finance/domain/finance_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('sends authenticated writes with stable client-generated IDs', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.method == 'GET') {
        return http.Response(
          jsonEncode({'success': true, 'data': <Object>[]}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response(
        jsonEncode({'success': true, 'data': <String, Object>{}}),
        201,
        headers: {'content-type': 'application/json'},
      );
    });
    final repository = _repository(client);
    const accountId = 'c0d4ab59-cdce-4b79-9a75-2f96e37814e2';

    final result = await repository.saveAccount(
      const FinanceAccount(
        id: accountId,
        name: 'Cash',
        type: FinanceAccountType.cash,
        initialBalanceMinorUnits: 1200,
      ),
    );

    expect(result.isRight(), isTrue);
    final write = requests.singleWhere((request) => request.method == 'POST');
    expect(write.url.host, 'us-east4-optio-77fd5.cloudfunctions.net');
    expect(write.url.path, '/financeService/v1/accounts');
    expect(write.headers['authorization'], 'Bearer firebase-id-token');
    expect(jsonDecode(write.body)['id'], accountId);
    expect(await repository.hasPendingChanges(), isFalse);
    client.close();
  });

  test(
    'refreshes the cache from the server after saving a transaction',
    () async {
      const accountId = 'c0d4ab59-cdce-4b79-9a75-2f96e37814e2';
      const categoryId = '687fad1a-0f7d-471c-b386-9a7d27b69f83';
      final requests = <http.Request>[];
      final remoteTransactions = <Object>[];
      final client = MockClient((request) async {
        requests.add(request);
        if (request.method == 'GET') {
          final data = switch (request.url.path) {
            '/financeService/v1/accounts' => [
              {
                'id': accountId,
                'name': 'Cash',
                'type': 'CASH',
                'initialBalanceMinor': 0,
                'currencyCode': 'USD',
                'bankName': null,
              },
            ],
            '/financeService/v1/categories' => [
              {
                'id': categoryId,
                'name': 'Food',
                'description': '',
                'type': 'BOTH',
              },
            ],
            '/financeService/v1/transactions' => remoteTransactions,
            _ => <Object>[],
          };
          return http.Response(
            jsonEncode({'success': true, 'data': data}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        remoteTransactions.add(jsonDecode(request.body));
        return http.Response(
          jsonEncode({'success': true, 'data': <String, Object>{}}),
          201,
          headers: {'content-type': 'application/json'},
        );
      });
      final store = _MemoryFinanceStore();
      final cache = SecureFinanceRepository(userId: 'cloud-user', store: store);
      final repository = FunctionsFinanceRepository(
        cache: cache,
        api: FunctionsFinanceApi(
          projectId: 'optio-77fd5',
          getIdToken: () async => 'firebase-id-token',
          client: client,
        ),
      );
      final transaction = FinanceTransaction(
        id: 'a0f4e3e1-9c2a-4daf-a3b6-ae0c47e13f85',
        accountId: accountId,
        categoryId: categoryId,
        type: FinanceTransactionType.expense,
        amountMinorUnits: 2550,
        date: DateTime.utc(2026, 12, 2),
        description: 'Lunch',
      );

      final result = await repository.saveTransaction(transaction);

      expect(
        result.fold((failure) => fail('Unexpected failure: $failure'), (
          snapshot,
        ) {
          expect(snapshot.transactions.single.id, transaction.id);
          expect(snapshot.transactions.single.date, transaction.date.toLocal());
          return snapshot.transactions.single;
        }),
        transaction.copyWith(date: transaction.date.toLocal()),
      );
      expect(
        requests.any(
          (request) =>
              request.method == 'POST' &&
              request.url.path == '/financeService/v1/transactions' &&
              request.headers['authorization'] == 'Bearer firebase-id-token',
        ),
        isTrue,
      );
      expect(
        (await cache.load()).fold(
          (failure) => fail('Unexpected cache failure: $failure'),
          (snapshot) => snapshot.transactions,
        ),
        [transaction.copyWith(date: transaction.date.toLocal())],
      );
      final cacheState = (await cache.loadCacheState()).fold(
        (failure) => fail('Unexpected cache failure: $failure'),
        (state) => state,
      );
      expect(cacheState.baseline, cacheState.snapshot);
      expect(await repository.hasPendingChanges(), isFalse);
      client.close();
    },
  );

  test('loads a cached snapshot without making a network request', () async {
    const category = FinanceCategory(
      id: '687fad1a-0f7d-471c-b386-9a7d27b69f83',
      name: 'Food',
      description: '',
    );
    final cache = SecureFinanceRepository(
      userId: 'cache-first',
      store: _MemoryFinanceStore(),
    );
    await cache.saveCategory(category);
    final client = MockClient(
      (_) async => throw StateError('A cached read must not use the network.'),
    );
    final repository = FunctionsFinanceRepository(
      cache: cache,
      api: FunctionsFinanceApi(
        projectId: 'optio-77fd5',
        getIdToken: () async => 'firebase-id-token',
        client: client,
      ),
    );

    final result = await repository.loadCachedState();

    expect(
      result.fold(
        (failure) => fail('Unexpected cache failure: $failure'),
        (state) => state.snapshot.categories,
      ),
      [category],
    );
    client.close();
  });

  test('legacy cache records do not block cloud-only finance writes', () async {
    const accountId = 'c0d4ab59-cdce-4b79-9a75-2f96e37814e2';
    const categoryId = '687fad1a-0f7d-471c-b386-9a7d27b69f83';
    final legacyTransaction = FinanceTransaction(
      id: 'a0f4e3e1-9c2a-4daf-a3b6-ae0c47e13f85',
      accountId: 'legacy-account',
      categoryId: 'legacy-category',
      type: FinanceTransactionType.expense,
      amountMinorUnits: 100,
      date: DateTime.utc(2026, 12, 1),
    );
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      final data = switch (request.url.path) {
        '/financeService/v1/accounts' => [
          {
            'id': accountId,
            'name': 'Cash',
            'type': 'CASH',
            'initialBalanceMinor': 0,
            'currencyCode': 'USD',
            'bankName': null,
          },
        ],
        '/financeService/v1/categories' => [
          {'id': categoryId, 'name': 'Food', 'description': '', 'type': 'BOTH'},
        ],
        _ => <Object>[],
      };
      return http.Response(
        jsonEncode({
          'success': true,
          'data': request.method == 'GET' ? data : <String, Object>{},
        }),
        request.method == 'GET' ? 200 : 201,
        headers: {'content-type': 'application/json'},
      );
    });
    final store = _MemoryFinanceStore()
      ..values['optio_finance_v1_cloud-only'] = jsonEncode({
        'schemaVersion': 2,
        'snapshot': FinanceSnapshot(transactions: [legacyTransaction]).toJson(),
        'baseline': null,
      });
    final repository = FunctionsFinanceRepository(
      cache: SecureFinanceRepository(userId: 'cloud-only', store: store),
      api: FunctionsFinanceApi(
        projectId: 'optio-77fd5',
        getIdToken: () async => 'firebase-id-token',
        client: client,
      ),
    );

    final accountResult = await repository.saveAccount(
      const FinanceAccount(
        id: 'd1d4ab59-cdce-4b79-9a75-2f96e37814e2',
        name: 'Emergency',
        type: FinanceAccountType.cash,
        initialBalanceMinorUnits: 0,
      ),
    );
    final categoryResult = await repository.saveCategory(
      const FinanceCategory(
        id: 'e1d4ab59-cdce-4b79-9a75-2f96e37814e2',
        name: 'Travel',
        description: '',
      ),
    );
    final transactionResult = await repository.saveTransaction(
      FinanceTransaction(
        id: 'f1d4ab59-cdce-4b79-9a75-2f96e37814e2',
        accountId: accountId,
        categoryId: categoryId,
        type: FinanceTransactionType.expense,
        amountMinorUnits: 100,
        date: DateTime.utc(2026, 12, 2),
      ),
    );

    expect(accountResult.isRight(), isTrue);
    expect(categoryResult.isRight(), isTrue);
    expect(transactionResult.isRight(), isTrue);
    final writes = requests.where((request) => request.method == 'POST');
    expect(writes.map((request) => request.url.path), [
      '/financeService/v1/accounts',
      '/financeService/v1/categories',
      '/financeService/v1/transactions',
    ]);
    expect(
      writes.any(
        (request) =>
            request.url.path == '/financeService/v1/transactions' &&
            jsonDecode(request.body)['id'] == legacyTransaction.id,
      ),
      isFalse,
    );
    expect(await repository.hasPendingChanges(), isFalse);
    client.close();
  });

  test(
    'skips legacy transactions with invalid references but syncs valid data',
    () async {
      const accountId = 'c0d4ab59-cdce-4b79-9a75-2f96e37814e2';
      const categoryId = '687fad1a-0f7d-471c-b386-9a7d27b69f83';
      const validTransactionId = 'a0f4e3e1-9c2a-4daf-a3b6-ae0c47e13f85';
      const budgetId = 'f8a916a0-e791-405d-837c-4c73310a64c4';
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode({'success': true, 'data': <Object>[]}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({'success': true, 'data': <String, Object>{}}),
          201,
          headers: {'content-type': 'application/json'},
        );
      });
      final store = _MemoryFinanceStore();
      final snapshot = FinanceSnapshot(
        accounts: [
          FinanceAccount(
            id: accountId,
            name: 'Cash',
            type: FinanceAccountType.cash,
            initialBalanceMinorUnits: 0,
          ),
          const FinanceAccount(
            id: 'a0f4e3e1-9c2a-4daf-a3b6-ae0c47e13f85',
            name: 'Bank',
            type: FinanceAccountType.bank,
            initialBalanceMinorUnits: 0,
            bankName: 'Bank One',
          ),
        ],
        categories: [
          FinanceCategory(id: categoryId, name: 'Food', description: ''),
          const FinanceCategory(
            id: 'b6d6c95d-c2af-4e15-8d08-9b48ccf8ad03',
            name: 'Travel',
            description: '',
          ),
        ],
        transactions: [
          FinanceTransaction(
            id: 'b6d6c95d-c2af-4e15-8d08-9b48ccf8ad03',
            accountId: 'legacy-account',
            categoryId: 'legacy-category',
            type: FinanceTransactionType.expense,
            amountMinorUnits: 100,
            date: DateTime.utc(2026, 12, 1),
          ),
          FinanceTransaction(
            id: validTransactionId,
            accountId: accountId,
            categoryId: categoryId,
            type: FinanceTransactionType.expense,
            amountMinorUnits: 200,
            date: DateTime.utc(2026, 12, 2),
          ),
        ],
        budgets: [
          FinanceBudget(
            id: budgetId,
            categoryId: categoryId,
            limitMinorUnits: 1000,
            period: FinanceBudgetPeriod.monthly,
          ),
        ],
      );
      store.values['optio_finance_v1_sync-user'] = jsonEncode({
        'schemaVersion': 2,
        'snapshot': snapshot.toJson(),
        'baseline': null,
      });
      final repository = FunctionsFinanceRepository(
        cache: SecureFinanceRepository(userId: 'sync-user', store: store),
        api: FunctionsFinanceApi(
          projectId: 'optio-77fd5',
          getIdToken: () async => 'firebase-id-token',
          client: client,
        ),
        synchronizeLegacyCache: true,
      );

      final result = await repository.load();

      expect(
        result.fold((failure) => failure, (_) => null),
        FinanceFailure.syncPending,
      );
      final writes = requests.where((request) => request.method == 'POST');
      final writePaths = writes.map((request) => request.url.path).toList();
      expect(writePaths, contains('/financeService/v1/transactions'));
      expect(writePaths, contains('/budgetService/v1/budgets'));
      expect(
        writes.any(
          (request) =>
              request.url.path == '/financeService/v1/transactions' &&
              jsonDecode(request.body)['id'] == validTransactionId,
        ),
        isTrue,
      );
      expect(await repository.hasPendingChanges(), isTrue);
      client.close();
    },
  );

  test(
    'repairs and syncs legacy transactions and budgets with unique references',
    () async {
      const accountId = 'c0d4ab59-cdce-4b79-9a75-2f96e37814e2';
      const categoryId = '687fad1a-0f7d-471c-b386-9a7d27b69f83';
      const transactionId = 'a0f4e3e1-9c2a-4daf-a3b6-ae0c47e13f85';
      const budgetId = 'f8a916a0-e791-405d-837c-4c73310a64c4';
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        final isWrite = request.method != 'GET';
        return http.Response(
          jsonEncode({
            'success': true,
            'data': isWrite ? <String, Object>{} : <Object>[],
          }),
          isWrite ? 201 : 200,
          headers: {'content-type': 'application/json'},
        );
      });
      final store = _MemoryFinanceStore();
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
            id: transactionId,
            accountId: 'legacy-account',
            categoryId: 'legacy-category',
            type: FinanceTransactionType.expense,
            amountMinorUnits: 200,
            date: DateTime.utc(2026, 12, 2),
          ),
        ],
        budgets: const [
          FinanceBudget(
            id: budgetId,
            categoryId: 'legacy-category',
            limitMinorUnits: 1000,
            period: FinanceBudgetPeriod.monthly,
          ),
        ],
      );
      store.values['optio_finance_v1_sync-user'] = jsonEncode({
        'schemaVersion': 2,
        'snapshot': snapshot.toJson(),
        'baseline': snapshot.toJson(),
      });
      final cache = SecureFinanceRepository(
        userId: 'sync-user',
        store: store,
        normalizeLegacyIdsForBackend: true,
      );
      final repository = FunctionsFinanceRepository(
        cache: cache,
        api: FunctionsFinanceApi(
          projectId: 'optio-77fd5',
          getIdToken: () async => 'firebase-id-token',
          client: client,
        ),
        synchronizeLegacyCache: true,
      );

      final result = await repository.load();

      expect(result.isRight(), isTrue);
      final writePaths = requests
          .where((request) => request.method == 'POST')
          .map((request) => request.url.path)
          .toList();
      expect(writePaths, contains('/financeService/v1/transactions'));
      expect(writePaths, contains('/budgetService/v1/budgets'));
      expect(await repository.hasPendingChanges(), isFalse);
      expect(
        (await cache.load()).fold(
          (failure) => fail('Unexpected cache failure: $failure'),
          (snapshot) => snapshot,
        ),
        FinanceSnapshot.empty,
      );
      client.close();
    },
  );

  test(
    'reuses remote account and category IDs when their unique identities match',
    () async {
      const localAccountId = 'ec0f6a4e-eaef-4d01-ae2c-85cf6976ba7d';
      const remoteAccountId = 'c0d4ab59-cdce-4b79-9a75-2f96e37814e2';
      const localCategoryId = '4c4ae018-9bc5-47e0-a275-b8bba54aa3b0';
      const remoteCategoryId = '687fad1a-0f7d-471c-b386-9a7d27b69f83';
      const transactionId = 'a0f4e3e1-9c2a-4daf-a3b6-ae0c47e13f85';
      const budgetId = 'f8a916a0-e791-405d-837c-4c73310a64c4';
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        if (request.method == 'GET') {
          final data = switch (request.url.path) {
            '/financeService/v1/accounts' => [
              {
                'id': remoteAccountId,
                'name': 'Cash',
                'type': 'CASH',
                'initialBalanceMinor': 0,
                'currencyCode': 'USD',
                'bankName': null,
              },
            ],
            '/financeService/v1/categories' => [
              {
                'id': remoteCategoryId,
                'name': 'Food',
                'description': '',
                'type': 'BOTH',
              },
            ],
            _ => <Object>[],
          };
          return http.Response(
            jsonEncode({'success': true, 'data': data}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({'success': true, 'data': <String, Object>{}}),
          201,
          headers: {'content-type': 'application/json'},
        );
      });
      final store = _MemoryFinanceStore();
      final snapshot = FinanceSnapshot(
        accounts: const [
          FinanceAccount(
            id: localAccountId,
            name: 'Cash',
            type: FinanceAccountType.cash,
            initialBalanceMinorUnits: 0,
          ),
        ],
        categories: const [
          FinanceCategory(id: localCategoryId, name: 'Food', description: ''),
        ],
        transactions: [
          FinanceTransaction(
            id: transactionId,
            accountId: localAccountId,
            categoryId: localCategoryId,
            type: FinanceTransactionType.expense,
            amountMinorUnits: 200,
            date: DateTime.utc(2026, 12, 2),
          ),
        ],
        budgets: const [
          FinanceBudget(
            id: budgetId,
            categoryId: localCategoryId,
            limitMinorUnits: 1000,
            period: FinanceBudgetPeriod.monthly,
          ),
        ],
      );
      store.values['optio_finance_v1_sync-user'] = jsonEncode({
        'schemaVersion': 2,
        'snapshot': snapshot.toJson(),
        'baseline': null,
      });
      final repository = FunctionsFinanceRepository(
        cache: SecureFinanceRepository(
          userId: 'sync-user',
          store: store,
          normalizeLegacyIdsForBackend: true,
        ),
        api: FunctionsFinanceApi(
          projectId: 'optio-77fd5',
          getIdToken: () async => 'firebase-id-token',
          client: client,
        ),
        synchronizeLegacyCache: true,
      );

      final result = await repository.load();

      expect(result.isRight(), isTrue);
      final writes = requests.where((request) => request.method == 'POST');
      expect(
        writes.any(
          (request) => request.url.path == '/financeService/v1/accounts',
        ),
        isFalse,
      );
      expect(
        writes.any(
          (request) => request.url.path == '/financeService/v1/categories',
        ),
        isFalse,
      );
      final transactionWrite = writes.singleWhere(
        (request) => request.url.path == '/financeService/v1/transactions',
      );
      expect(jsonDecode(transactionWrite.body)['accountId'], remoteAccountId);
      expect(jsonDecode(transactionWrite.body)['categoryId'], remoteCategoryId);
      final budgetWrite = writes.singleWhere(
        (request) => request.url.path == '/budgetService/v1/budgets',
      );
      expect(jsonDecode(budgetWrite.body)['categoryId'], remoteCategoryId);
      expect(await repository.hasPendingChanges(), isFalse);
      client.close();
    },
  );

  test(
    'rejects transactions whose references are absent from cloud data',
    () async {
      const accountId = 'c0d4ab59-cdce-4b79-9a75-2f96e37814e2';
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        if (request.method == 'GET') {
          final accounts = request.url.path == '/financeService/v1/accounts'
              ? [
                  {
                    'id': accountId,
                    'name': 'Cash',
                    'type': 'CASH',
                    'initialBalanceMinor': 0,
                    'currencyCode': 'USD',
                    'bankName': null,
                  },
                ]
              : <Object>[];
          return http.Response(
            jsonEncode({'success': true, 'data': accounts}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({'success': true, 'data': <String, Object>{}}),
          201,
          headers: {'content-type': 'application/json'},
        );
      });
      final cache = SecureFinanceRepository(
        userId: 'missing-reference',
        store: _MemoryFinanceStore(),
      );
      final repository = FunctionsFinanceRepository(
        cache: cache,
        api: FunctionsFinanceApi(
          projectId: 'optio-77fd5',
          getIdToken: () async => 'firebase-id-token',
          client: client,
        ),
      );

      final result = await repository.saveTransaction(
        FinanceTransaction(
          id: 'a0f4e3e1-9c2a-4daf-a3b6-ae0c47e13f85',
          accountId: accountId,
          categoryId: '687fad1a-0f7d-471c-b386-9a7d27b69f83',
          type: FinanceTransactionType.expense,
          amountMinorUnits: 2550,
          date: DateTime.utc(2026, 12, 2),
        ),
      );

      expect(
        result.fold((failure) => failure, (_) => null),
        FinanceFailure.invalidTransactionReferences,
      );
      expect(requests.any((request) => request.method == 'POST'), isFalse);
      expect(
        (await cache.load()).fold(
          (failure) => fail('Unexpected cache failure: $failure'),
          (snapshot) => snapshot.transactions,
        ),
        isEmpty,
      );
      client.close();
    },
  );

  test(
    'maps cloud reference rejection to the transaction references failure',
    () async {
      const accountId = 'c0d4ab59-cdce-4b79-9a75-2f96e37814e2';
      const categoryId = '687fad1a-0f7d-471c-b386-9a7d27b69f83';
      final client = MockClient((request) async {
        if (request.method == 'GET') {
          final data = switch (request.url.path) {
            '/financeService/v1/accounts' => [
              {
                'id': accountId,
                'name': 'Cash',
                'type': 'CASH',
                'initialBalanceMinor': 0,
                'currencyCode': 'USD',
                'bankName': null,
              },
            ],
            '/financeService/v1/categories' => [
              {
                'id': categoryId,
                'name': 'Food',
                'description': '',
                'type': 'BOTH',
              },
            ],
            _ => <Object>[],
          };
          return http.Response(
            jsonEncode({'success': true, 'data': data}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({
            'success': false,
            'error': {
              'code': 'ACCOUNT_NOT_FOUND',
              'message': 'The account was not found.',
            },
          }),
          404,
          headers: {'content-type': 'application/json'},
        );
      });
      final repository = FunctionsFinanceRepository(
        cache: SecureFinanceRepository(
          userId: 'cloud-reference-race',
          store: _MemoryFinanceStore(),
        ),
        api: FunctionsFinanceApi(
          projectId: 'optio-77fd5',
          getIdToken: () async => 'firebase-id-token',
          client: client,
        ),
      );

      final result = await repository.saveTransaction(
        FinanceTransaction(
          id: 'a0f4e3e1-9c2a-4daf-a3b6-ae0c47e13f85',
          accountId: accountId,
          categoryId: categoryId,
          type: FinanceTransactionType.expense,
          amountMinorUnits: 2550,
          date: DateTime.utc(2026, 12, 2),
        ),
      );

      expect(
        result.fold((failure) => failure, (_) => null),
        FinanceFailure.invalidTransactionReferences,
      );
      client.close();
    },
  );

  test(
    'does not create accounts or transactions when account identity is ambiguous',
    () async {
      const localAccountId = 'ec0f6a4e-eaef-4d01-ae2c-85cf6976ba7d';
      const categoryId = '687fad1a-0f7d-471c-b386-9a7d27b69f83';
      const transactionId = 'a0f4e3e1-9c2a-4daf-a3b6-ae0c47e13f85';
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        if (request.method == 'GET') {
          final data = switch (request.url.path) {
            '/financeService/v1/accounts' => [
              {
                'id': 'c0d4ab59-cdce-4b79-9a75-2f96e37814e2',
                'name': 'Cash',
                'type': 'CASH',
                'initialBalanceMinor': 0,
                'currencyCode': 'USD',
                'bankName': null,
              },
              {
                'id': 'e31a1524-a664-4ab8-9e22-fb2cbab8cc87',
                'name': 'Cash',
                'type': 'CASH',
                'initialBalanceMinor': 0,
                'currencyCode': 'USD',
                'bankName': null,
              },
            ],
            '/financeService/v1/categories' => [
              {
                'id': categoryId,
                'name': 'Food',
                'description': '',
                'type': 'BOTH',
              },
            ],
            _ => <Object>[],
          };
          return http.Response(
            jsonEncode({'success': true, 'data': data}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({'success': true, 'data': <String, Object>{}}),
          201,
          headers: {'content-type': 'application/json'},
        );
      });
      final store = _MemoryFinanceStore();
      final snapshot = FinanceSnapshot(
        accounts: const [
          FinanceAccount(
            id: localAccountId,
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
            id: transactionId,
            accountId: localAccountId,
            categoryId: categoryId,
            type: FinanceTransactionType.expense,
            amountMinorUnits: 200,
            date: DateTime.utc(2026, 12, 2),
          ),
        ],
      );
      store.values['optio_finance_v1_sync-user'] = jsonEncode({
        'schemaVersion': 2,
        'snapshot': snapshot.toJson(),
        'baseline': null,
      });
      final repository = FunctionsFinanceRepository(
        cache: SecureFinanceRepository(userId: 'sync-user', store: store),
        api: FunctionsFinanceApi(
          projectId: 'optio-77fd5',
          getIdToken: () async => 'firebase-id-token',
          client: client,
        ),
        synchronizeLegacyCache: true,
      );

      final result = await repository.load();

      expect(
        result.fold((failure) => failure, (_) => null),
        FinanceFailure.syncPending,
      );
      final writes = requests.where((request) => request.method == 'POST');
      expect(
        writes.any(
          (request) =>
              request.url.path == '/financeService/v1/accounts' ||
              request.url.path == '/financeService/v1/transactions',
        ),
        isFalse,
      );
      expect(await repository.hasPendingChanges(), isTrue);
      client.close();
    },
  );

  test(
    'keeps the refreshed server snapshot in cache for the next startup',
    () async {
      const account = FinanceAccount(
        id: 'c0d4ab59-cdce-4b79-9a75-2f96e37814e2',
        name: 'Cash',
        type: FinanceAccountType.cash,
        initialBalanceMinorUnits: 0,
      );
      final snapshot = FinanceSnapshot(accounts: const [account]);
      final store = _MemoryFinanceStore()
        ..values['optio_finance_v1_warm-cache'] = jsonEncode({
          'schemaVersion': 2,
          'snapshot': snapshot.toJson(),
          'baseline': snapshot.toJson(),
        });
      final client = MockClient((request) async {
        final data = request.url.path == '/financeService/v1/accounts'
            ? [
                {
                  'id': account.id,
                  'name': account.name,
                  'type': 'CASH',
                  'initialBalanceMinor': 0,
                  'currencyCode': 'USD',
                  'bankName': null,
                },
              ]
            : <Object>[];
        return http.Response(
          jsonEncode({'success': true, 'data': data}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final cache = SecureFinanceRepository(userId: 'warm-cache', store: store);
      final repository = FunctionsFinanceRepository(
        cache: cache,
        api: FunctionsFinanceApi(
          projectId: 'optio-77fd5',
          getIdToken: () async => 'firebase-id-token',
          client: client,
        ),
      );

      final result = await repository.load();

      expect(result.isRight(), isTrue);
      expect(
        (await cache.load()).fold(
          (failure) => fail('Unexpected cache failure: $failure'),
          (value) => value.accounts,
        ),
        [account],
      );
      expect(
        (await cache.loadCacheState()).fold(
          (failure) => fail('Unexpected cache failure: $failure'),
          (state) => state.baseline,
        ),
        snapshot,
      );
      client.close();
    },
  );

  test(
    'returns the cache separately when the remote refresh is offline',
    () async {
      final store = _MemoryFinanceStore();
      final cache = SecureFinanceRepository(
        userId: 'offline-user',
        store: store,
      );
      await cache.saveCategory(
        const FinanceCategory(
          id: 'local-category',
          name: 'Food',
          description: '',
        ),
      );
      final client = MockClient(
        (_) async => throw http.ClientException('Network unavailable'),
      );
      final repository = FunctionsFinanceRepository(
        cache: cache,
        api: FunctionsFinanceApi(
          projectId: 'optio-77fd5',
          getIdToken: () async => 'firebase-id-token',
          client: client,
        ),
      );

      final result = await repository.load();

      expect(
        result.fold((failure) => failure, (_) => null),
        FinanceFailure.backendUnavailable,
      );
      expect(
        (await repository.loadCachedState()).fold(
          (failure) => fail('Unexpected cache failure: $failure'),
          (state) => state.snapshot.categories.single.name,
        ),
        'Food',
      );
      expect(await repository.hasPendingChanges(), isTrue);
      client.close();
    },
  );

  test('does not persist finance writes when the backend is offline', () async {
    final store = _MemoryFinanceStore();
    final cache = SecureFinanceRepository(
      userId: 'offline-write',
      store: store,
    );
    final client = MockClient(
      (_) async => throw http.ClientException('Network unavailable'),
    );
    final repository = FunctionsFinanceRepository(
      cache: cache,
      api: FunctionsFinanceApi(
        projectId: 'optio-77fd5',
        getIdToken: () async => 'firebase-id-token',
        client: client,
      ),
    );
    const account = FinanceAccount(
      id: 'c0d4ab59-cdce-4b79-9a75-2f96e37814e2',
      name: 'Cash',
      type: FinanceAccountType.cash,
      initialBalanceMinorUnits: 1200,
    );

    final result = await repository.saveAccount(account);

    expect(
      result.fold((failure) => failure, (_) => null),
      FinanceFailure.backendUnavailable,
    );
    expect(await repository.hasPendingChanges(), isFalse);
    expect(
      (await cache.load()).fold(
        (failure) => <FinanceAccount>[],
        (snapshot) => snapshot.accounts,
      ),
      isEmpty,
    );
    client.close();
  });

  test('maps SQL Connect DTOs into the finance snapshot', () async {
    final client = MockClient((request) async {
      final path = request.url.path;
      final data = switch (path) {
        '/financeService/v1/accounts' => [
          {
            'id': 'e31a1524-a664-4ab8-9e22-fb2cbab8cc87',
            'name': 'Bank',
            'type': 'BANK',
            'initialBalanceMinor': '1200',
            'bankName': 'Bank One',
          },
        ],
        '/financeService/v1/categories' => [
          {
            'id': '687fad1a-0f7d-471c-b386-9a7d27b69f83',
            'name': 'Food',
            'description': 'Meals',
          },
        ],
        '/financeService/v1/transactions' => [
          {
            'id': 'c9a67716-9623-457c-9e0a-034050c36bc1',
            'accountId': 'e31a1524-a664-4ab8-9e22-fb2cbab8cc87',
            'categoryId': '687fad1a-0f7d-471c-b386-9a7d27b69f83',
            'type': 'EXPENSE',
            'amountMinor': '2500',
            'date': '2026-03-10T12:00:00.000Z',
            'description': 'Lunch',
          },
        ],
        '/budgetService/v1/budgets' => [
          {
            'id': 'f8a916a0-e791-405d-837c-4c73310a64c4',
            'categoryId': '687fad1a-0f7d-471c-b386-9a7d27b69f83',
            'limitMinor': '5000',
            'period': 'MONTHLY',
          },
        ],
        _ => throw StateError('Unexpected endpoint: $path'),
      };
      return http.Response(
        jsonEncode({'success': true, 'data': data}),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final repository = _repository(client);

    final result = await repository.load();
    final snapshot = result.fold(
      (failure) => fail('Unexpected repository failure: $failure'),
      (value) => value,
    );

    expect(snapshot.accounts.single.initialBalanceMinorUnits, 1200);
    expect(snapshot.accounts.single.bankName, 'Bank One');
    expect(snapshot.categories.single.description, 'Meals');
    expect(snapshot.transactions.single.amountMinorUnits, 2500);
    expect(snapshot.transactions.single.type, FinanceTransactionType.expense);
    expect(snapshot.budgets.single.limitMinorUnits, 5000);
    expect(snapshot.budgets.single.period, FinanceBudgetPeriod.monthly);
    client.close();
  });
}

FunctionsFinanceRepository _repository(http.Client client) {
  return FunctionsFinanceRepository(
    cache: SecureFinanceRepository(
      userId: 'sync-user',
      store: _MemoryFinanceStore(),
    ),
    api: FunctionsFinanceApi(
      projectId: 'optio-77fd5',
      getIdToken: () async => 'firebase-id-token',
      client: client,
    ),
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
