import 'dart:async';
import 'dart:convert';

import 'package:final_project/features/finance/data/functions_finance_repository.dart';
import 'package:final_project/features/finance/data/secure_finance_repository.dart';
import 'package:final_project/features/finance/domain/finance_models.dart'
    as finance;
import 'package:final_project/features/finance/presentation/finance_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('shows cached data before refreshing it from the server', () async {
    const cachedAccount = finance.FinanceAccount(
      id: 'c0d4ab59-cdce-4b79-9a75-2f96e37814e2',
      name: 'Cash',
      type: finance.FinanceAccountType.cash,
      initialBalanceMinorUnits: 0,
    );
    final remoteAccount = cachedAccount.copyWith(name: 'Cloud Cash');
    final cachedSnapshot = finance.FinanceSnapshot(
      accounts: const [cachedAccount],
    );
    final store = _MemoryFinanceStore()
      ..values['optio_finance_v1_cache-first'] = jsonEncode({
        'schemaVersion': 2,
        'snapshot': cachedSnapshot.toJson(),
        'baseline': cachedSnapshot.toJson(),
      });
    final requestStarted = Completer<void>();
    final releaseRequests = Completer<void>();
    final client = MockClient((request) async {
      if (!requestStarted.isCompleted) requestStarted.complete();
      await releaseRequests.future;
      final data = request.url.path == '/financeService/v1/accounts'
          ? [
              {
                'id': remoteAccount.id,
                'name': remoteAccount.name,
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
    final repository = FunctionsFinanceRepository(
      cache: SecureFinanceRepository(userId: 'cache-first', store: store),
      api: FunctionsFinanceApi(
        projectId: 'optio-77fd5',
        getIdToken: () async => 'firebase-id-token',
        client: client,
      ),
    );
    final container = ProviderContainer(
      overrides: [financeRepositoryProvider.overrideWithValue(repository)],
    );
    final refreshCompleted = Completer<void>();
    final refreshSubscription = container.listen(
      financeSnapshotRefreshProvider,
      (previous, next) {
        if (previous?.isRefreshing == true && !next.isRefreshing) {
          refreshCompleted.complete();
        }
      },
    );
    final snapshotSubscription = container.listen(
      financeSnapshotProvider,
      (_, _) {},
    );
    addTearDown(() {
      if (!releaseRequests.isCompleted) releaseRequests.complete();
      refreshSubscription.close();
      snapshotSubscription.close();
      container.dispose();
      client.close();
    });

    final initial = await container
        .read(financeSnapshotProvider.future)
        .timeout(const Duration(seconds: 1));
    await requestStarted.future.timeout(const Duration(seconds: 1));
    expect(initial, cachedSnapshot);
    expect(
      container.read(financeSnapshotProvider).value?.accounts.single.name,
      'Cash',
    );

    releaseRequests.complete();
    await refreshCompleted.future.timeout(const Duration(seconds: 1));

    expect(
      container.read(financeSnapshotProvider).value?.accounts.single.name,
      'Cloud Cash',
    );
  });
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
