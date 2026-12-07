// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'finance_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(financeKeyValueStore)
const financeKeyValueStoreProvider = FinanceKeyValueStoreProvider._();

final class FinanceKeyValueStoreProvider
    extends
        $FunctionalProvider<
          FinanceKeyValueStore,
          FinanceKeyValueStore,
          FinanceKeyValueStore
        >
    with $Provider<FinanceKeyValueStore> {
  const FinanceKeyValueStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'financeKeyValueStoreProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$financeKeyValueStoreHash();

  @$internal
  @override
  $ProviderElement<FinanceKeyValueStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FinanceKeyValueStore create(Ref ref) {
    return financeKeyValueStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FinanceKeyValueStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FinanceKeyValueStore>(value),
    );
  }
}

String _$financeKeyValueStoreHash() =>
    r'367c17327684adfb50911ce519585e8a69b04545';

@ProviderFor(financeRepository)
const financeRepositoryProvider = FinanceRepositoryProvider._();

final class FinanceRepositoryProvider
    extends
        $FunctionalProvider<
          FinanceRepository,
          FinanceRepository,
          FinanceRepository
        >
    with $Provider<FinanceRepository> {
  const FinanceRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'financeRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$financeRepositoryHash();

  @$internal
  @override
  $ProviderElement<FinanceRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FinanceRepository create(Ref ref) {
    return financeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FinanceRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FinanceRepository>(value),
    );
  }
}

String _$financeRepositoryHash() => r'ca810eaebcd057fa8b810ee189c1a870b4d72db1';

@ProviderFor(financeSyncPending)
const financeSyncPendingProvider = FinanceSyncPendingProvider._();

final class FinanceSyncPendingProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  const FinanceSyncPendingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'financeSyncPendingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$financeSyncPendingHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return financeSyncPending(ref);
  }
}

String _$financeSyncPendingHash() =>
    r'3f999375c05da8fd7a964c3a93d3b3e093f4df53';

@ProviderFor(financeSnapshot)
const financeSnapshotProvider = FinanceSnapshotProvider._();

final class FinanceSnapshotProvider
    extends
        $FunctionalProvider<
          AsyncValue<FinanceSnapshot>,
          FinanceSnapshot,
          FutureOr<FinanceSnapshot>
        >
    with $FutureModifier<FinanceSnapshot>, $FutureProvider<FinanceSnapshot> {
  const FinanceSnapshotProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'financeSnapshotProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$financeSnapshotHash();

  @$internal
  @override
  $FutureProviderElement<FinanceSnapshot> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<FinanceSnapshot> create(Ref ref) {
    return financeSnapshot(ref);
  }
}

String _$financeSnapshotHash() => r'c5eda6c4bf0fc2702061fba7526a320d0084a998';

@ProviderFor(FinanceController)
const financeControllerProvider = FinanceControllerProvider._();

final class FinanceControllerProvider
    extends $NotifierProvider<FinanceController, bool> {
  const FinanceControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'financeControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$financeControllerHash();

  @$internal
  @override
  FinanceController create() => FinanceController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$financeControllerHash() => r'4223c45375fc78a02cd24feafcc4c93cba61e030';

abstract class _$FinanceController extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
