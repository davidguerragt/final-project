import 'package:firebase_auth/firebase_auth.dart';
import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/firebase/firebase_bootstrap.dart';
import '../../data/repositories/firebase_auth_repository.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

part 'auth_providers.g.dart';

@riverpod
AuthRepository authRepository(Ref ref) {
  final auth = FirebaseBootstrap.isInitialized ? FirebaseAuth.instance : null;
  return FirebaseAuthRepository(auth);
}

@riverpod
Stream<AuthUser?> authState(Ref ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
}

@riverpod
class AuthController extends _$AuthController {
  @override
  bool build() => false;

  Future<AuthFailure?> signIn({
    required String email,
    required String password,
  }) {
    return _submit(
      () => ref
          .read(authRepositoryProvider)
          .signIn(email: email, password: password),
    );
  }

  Future<AuthFailure?> signUp({
    required String email,
    required String password,
  }) {
    return _submit(
      () => ref
          .read(authRepositoryProvider)
          .signUp(email: email, password: password),
    );
  }

  Future<AuthFailure?> sendPasswordResetEmail({required String email}) {
    return _submit(
      () =>
          ref.read(authRepositoryProvider).sendPasswordResetEmail(email: email),
    );
  }

  Future<AuthFailure?> updateProfile({
    required String displayName,
    required String email,
    String? currentPassword,
  }) {
    return _submit(
      () => ref
          .read(authRepositoryProvider)
          .updateProfile(
            displayName: displayName,
            email: email,
            currentPassword: currentPassword,
          ),
    );
  }

  Future<AuthFailure?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _submit(
      () => ref
          .read(authRepositoryProvider)
          .changePassword(
            currentPassword: currentPassword,
            newPassword: newPassword,
          ),
    );
  }

  Future<AuthFailure?> signOut() {
    return _submit(() => ref.read(authRepositoryProvider).signOut());
  }

  Future<AuthFailure?> _submit<T>(
    Future<Either<AuthFailure, T>> Function() operation,
  ) async {
    state = true;
    try {
      final result = await operation();
      return result.fold<AuthFailure?>((failure) => failure, (_) => null);
    } finally {
      state = false;
    }
  }
}
