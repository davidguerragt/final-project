import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_providers.g.dart';

const _localeStorageKey = 'optio_profile_language_v1';

@Riverpod(keepAlive: true)
class PreferredLocale extends _$PreferredLocale {
  @override
  Future<Locale?> build() async {
    final languageCode = await const FlutterSecureStorage().read(
      key: _localeStorageKey,
    );
    if (languageCode == null) return null;

    return switch (languageCode) {
      'en' => const Locale('en'),
      'es' => const Locale('es'),
      _ => throw FormatException('Unsupported saved language: $languageCode'),
    };
  }

  Future<void> setLanguage(String languageCode) async {
    if (languageCode != 'en' && languageCode != 'es') {
      throw ArgumentError.value(languageCode, 'languageCode');
    }

    final result = await AsyncValue.guard<Locale?>(() async {
      await const FlutterSecureStorage().write(
        key: _localeStorageKey,
        value: languageCode,
      );
      return Locale(languageCode);
    });
    state = result;
  }
}
