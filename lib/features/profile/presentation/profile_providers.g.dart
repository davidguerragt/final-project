// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PreferredLocale)
const preferredLocaleProvider = PreferredLocaleProvider._();

final class PreferredLocaleProvider
    extends $AsyncNotifierProvider<PreferredLocale, Locale?> {
  const PreferredLocaleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'preferredLocaleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$preferredLocaleHash();

  @$internal
  @override
  PreferredLocale create() => PreferredLocale();
}

String _$preferredLocaleHash() => r'3c3ba9068adf1f499ae5b2cca1b63fc76d7ea884';

abstract class _$PreferredLocale extends $AsyncNotifier<Locale?> {
  FutureOr<Locale?> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<AsyncValue<Locale?>, Locale?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Locale?>, Locale?>,
              AsyncValue<Locale?>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
