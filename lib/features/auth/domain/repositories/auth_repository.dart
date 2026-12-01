import 'package:fpdart/fpdart.dart';

import '../entities/auth_user.dart';

enum AuthFailure {
  firebaseNotConfigured,
  emailAlreadyInUse,
  invalidEmail,
  weakPassword,
  wrongCredentials,
  currentPasswordRequired,
  requiresRecentLogin,
  invalidDisplayName,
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

  Future<Either<AuthFailure, AuthUser>> updateProfile({
    required String displayName,
    required String email,
    String? currentPassword,
  });

  Future<Either<AuthFailure, Unit>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<Either<AuthFailure, Unit>> signOut();
}
