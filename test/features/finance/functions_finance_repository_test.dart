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

  test('returns cached finance data when the backend is offline', () async {
    final store = _MemoryFinanceStore();
    final cache = SecureFinanceRepository(userId: 'offline-user', store: store);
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
      result.fold((failure) => failure, (snapshot) => snapshot.categories),
      hasLength(1),
    );
    expect(await repository.hasPendingChanges(), isTrue);
    client.close();
  });

  test(
    'keeps offline writes in the encrypted cache for a later retry',
    () async {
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
        FinanceFailure.syncPending,
      );
      expect(await repository.hasPendingChanges(), isTrue);
      expect(
        (await cache.load()).fold(
          (failure) => <FinanceAccount>[],
          (snapshot) => snapshot.accounts,
        ),
        contains(account),
      );
      client.close();
    },
  );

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
