import 'package:flutter_test/flutter_test.dart';
import 'package:final_project/features/auth/domain/validators/auth_validators.dart';

void main() {
  group('AuthValidators.isEmailValid', () {
    test('accepts a complete email address', () {
      expect(AuthValidators.isEmailValid('person@example.com'), isTrue);
    });

    test('rejects malformed or blank email addresses', () {
      expect(AuthValidators.isEmailValid('person@'), isFalse);
      expect(AuthValidators.isEmailValid(''), isFalse);
    });
  });

  group('AuthValidators.isPasswordValid', () {
    test('requires eight characters, a letter, and a number', () {
      expect(AuthValidators.isPasswordValid('password1'), isTrue);
      expect(AuthValidators.isPasswordValid('short1'), isFalse);
      expect(AuthValidators.isPasswordValid('password'), isFalse);
    });
  });
}
