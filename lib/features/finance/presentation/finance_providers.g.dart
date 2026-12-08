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

String _$financeRepositoryHash() => r'5ff2ca62066995769c31f05b6ffcc51c6ba2597b';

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

@ProviderFor(FinanceSnapshotLoader)
const financeSnapshotLoaderProvider = FinanceSnapshotLoaderProvider._();

final class FinanceSnapshotLoaderProvider
    extends $AsyncNotifierProvider<FinanceSnapshotLoader, FinanceSnapshot> {
  const FinanceSnapshotLoaderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'financeSnapshotLoaderProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$financeSnapshotLoaderHash();

  @$internal
  @override
  FinanceSnapshotLoader create() => FinanceSnapshotLoader();
}

String _$financeSnapshotLoaderHash() =>
    r'585430ec08a3d1645676c230ba015e89ecd15c72';

abstract class _$FinanceSnapshotLoader extends $AsyncNotifier<FinanceSnapshot> {
  FutureOr<FinanceSnapshot> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<AsyncValue<FinanceSnapshot>, FinanceSnapshot>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<FinanceSnapshot>, FinanceSnapshot>,
              AsyncValue<FinanceSnapshot>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

@ProviderFor(FinanceSnapshotRefresh)
const financeSnapshotRefreshProvider = FinanceSnapshotRefreshProvider._();

final class FinanceSnapshotRefreshProvider
    extends
        $NotifierProvider<
          FinanceSnapshotRefresh,
          FinanceSnapshotRefreshStatus
        > {
  const FinanceSnapshotRefreshProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'financeSnapshotRefreshProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$financeSnapshotRefreshHash();

  @$internal
  @override
  FinanceSnapshotRefresh create() => FinanceSnapshotRefresh();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FinanceSnapshotRefreshStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FinanceSnapshotRefreshStatus>(value),
    );
  }
}

String _$financeSnapshotRefreshHash() =>
    r'4a1b76265fc6f519fec4b90d16501c8e8f06dc54';

abstract class _$FinanceSnapshotRefresh
    extends $Notifier<FinanceSnapshotRefreshStatus> {
  FinanceSnapshotRefreshStatus build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref =
        this.ref
            as $Ref<FinanceSnapshotRefreshStatus, FinanceSnapshotRefreshStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                FinanceSnapshotRefreshStatus,
                FinanceSnapshotRefreshStatus
              >,
              FinanceSnapshotRefreshStatus,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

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

String _$financeControllerHash() => r'eca5d4c1f5ff74c5c411c37aefd5291d076d0b83';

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
