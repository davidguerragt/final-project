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
}
