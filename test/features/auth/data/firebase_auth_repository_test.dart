import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:final_project/features/auth/domain/repositories/auth_repository.dart';

void main() {
  test(
    'returns a configuration failure when Firebase is unavailable',
    () async {
      final repository = FirebaseAuthRepository(null);

      final result = await repository.signIn(
        email: 'person@example.com',
        password: 'password1',
      );

      expect(
        result.fold((failure) => failure, (_) => null),
        AuthFailure.firebaseNotConfigured,
      );
    },
  );

  test('profile changes require configured Firebase', () async {
    final repository = FirebaseAuthRepository(null);

    final profileResult = await repository.updateProfile(
      displayName: 'Alex',
      email: 'alex@example.com',
    );
    final passwordResult = await repository.changePassword(
      currentPassword: 'oldPassword1',
      newPassword: 'newPassword2',
    );

    expect(
      profileResult.fold((failure) => failure, (_) => null),
      AuthFailure.firebaseNotConfigured,
    );
    expect(
      passwordResult.fold((failure) => failure, (_) => null),
      AuthFailure.firebaseNotConfigured,
    );
  });
}
