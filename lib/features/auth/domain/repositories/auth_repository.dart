import 'package:fpdart/fpdart.dart';

import '../entities/auth_user.dart';

enum AuthFailure {
  firebaseNotConfigured,
  emailAlreadyInUse,
  invalidEmail,
  weakPassword,
  wrongCredentials,
  tooManyRequests,
  network,
  unknown,
}

abstract interface class AuthRepository {
  AuthUser? get currentUser;

  Stream<AuthUser?> get authStateChanges;

  Future<Either<AuthFailure, AuthUser>> signIn({
    required String email,
    required String password,
  });

  Future<Either<AuthFailure, AuthUser>> signUp({
    required String email,
    required String password,
  });

  Future<Either<AuthFailure, Unit>> sendPasswordResetEmail({
    required String email,
  });

  Future<Either<AuthFailure, Unit>> signOut();
}
