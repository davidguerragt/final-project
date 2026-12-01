import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:fpdart/fpdart.dart';

import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final firebase.FirebaseAuth? _auth;

  @override
  AuthUser? get currentUser => _mapUser(_auth?.currentUser);

  @override
  Stream<AuthUser?> get authStateChanges {
    final auth = _auth;
    if (auth == null) return Stream.value(null);

    return auth.userChanges().map(_mapUser);
  }

  @override
  Future<Either<AuthFailure, AuthUser>> signIn({
    required String email,
    required String password,
  }) async {
    final auth = _auth;
    if (auth == null) return const Left(AuthFailure.firebaseNotConfigured);

    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = _mapUser(credential.user);
      if (user == null) return const Left(AuthFailure.unknown);
      return Right(user);
    } on firebase.FirebaseAuthException catch (error) {
      return Left(_mapFailure(error.code));
    }
  }

  @override
  Future<Either<AuthFailure, AuthUser>> signUp({
    required String email,
    required String password,
  }) async {
    final auth = _auth;
    if (auth == null) return const Left(AuthFailure.firebaseNotConfigured);

    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = _mapUser(credential.user);
      if (user == null) return const Left(AuthFailure.unknown);
      return Right(user);
    } on firebase.FirebaseAuthException catch (error) {
      return Left(_mapFailure(error.code));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> sendPasswordResetEmail({
    required String email,
  }) async {
    final auth = _auth;
    if (auth == null) return const Left(AuthFailure.firebaseNotConfigured);

    try {
      await auth.sendPasswordResetEmail(email: email.trim());
      return const Right(unit);
    } on firebase.FirebaseAuthException catch (error) {
      return Left(_mapFailure(error.code));
    }
  }

  @override
  Future<Either<AuthFailure, AuthUser>> updateProfile({
    required String displayName,
    required String email,
    String? currentPassword,
  }) async {
    final auth = _auth;
    if (auth == null) return const Left(AuthFailure.firebaseNotConfigured);
    final user = auth.currentUser;
    if (user == null) return const Left(AuthFailure.unknown);

    final normalizedName = displayName.trim();
    final normalizedEmail = email.trim();
    if (normalizedName.isEmpty) {
      return const Left(AuthFailure.invalidDisplayName);
    }

    final emailChanged =
        normalizedEmail.toLowerCase() != user.email?.toLowerCase();
    if (emailChanged) {
      if (currentPassword == null || currentPassword.isEmpty) {
        return const Left(AuthFailure.currentPasswordRequired);
      }
      final reauthenticationFailure = await _reauthenticate(
        user,
        currentPassword,
      );
      if (reauthenticationFailure != null) {
        return Left(reauthenticationFailure);
      }
    }

    try {
      if (emailChanged) {
        await user.verifyBeforeUpdateEmail(normalizedEmail);
      }
      await user.updateDisplayName(normalizedName);
      await user.reload();
      final updatedUser = _mapUser(auth.currentUser);
      if (updatedUser == null) return const Left(AuthFailure.unknown);
      return Right(updatedUser);
    } on firebase.FirebaseAuthException catch (error) {
      return Left(_mapFailure(error.code));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final auth = _auth;
    if (auth == null) return const Left(AuthFailure.firebaseNotConfigured);
    final user = auth.currentUser;
    if (user == null) return const Left(AuthFailure.unknown);

    final reauthenticationFailure = await _reauthenticate(
      user,
      currentPassword,
    );
    if (reauthenticationFailure != null) {
      return Left(reauthenticationFailure);
    }

    try {
      await user.updatePassword(newPassword);
      return const Right(unit);
    } on firebase.FirebaseAuthException catch (error) {
      return Left(_mapFailure(error.code));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> signOut() async {
    final auth = _auth;
    if (auth == null) return const Left(AuthFailure.firebaseNotConfigured);

    try {
      await auth.signOut();
      return const Right(unit);
    } on firebase.FirebaseAuthException catch (error) {
      return Left(_mapFailure(error.code));
    }
  }

  static AuthUser? _mapUser(firebase.User? user) {
    if (user == null) return null;
    return AuthUser(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
    );
  }

  static Future<AuthFailure?> _reauthenticate(
    firebase.User user,
    String password,
  ) async {
    final email = user.email;
    if (email == null || email.isEmpty) return AuthFailure.wrongCredentials;

    try {
      final credential = firebase.EmailAuthProvider.credential(
        email: email,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);
      return null;
    } on firebase.FirebaseAuthException catch (error) {
      return _mapFailure(error.code);
    }
  }

  static AuthFailure _mapFailure(String code) {
    return switch (code) {
      'email-already-in-use' => AuthFailure.emailAlreadyInUse,
      'invalid-email' => AuthFailure.invalidEmail,
      'weak-password' => AuthFailure.weakPassword,
      'user-not-found' ||
      'user-mismatch' ||
      'wrong-password' ||
      'invalid-credential' => AuthFailure.wrongCredentials,
      'requires-recent-login' => AuthFailure.requiresRecentLogin,
      'too-many-requests' => AuthFailure.tooManyRequests,
      'network-request-failed' => AuthFailure.network,
      _ => AuthFailure.unknown,
    };
  }
}
