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

    return auth.authStateChanges().map(_mapUser);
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
    return AuthUser(id: user.uid, email: user.email ?? '');
  }

  static AuthFailure _mapFailure(String code) {
    return switch (code) {
      'email-already-in-use' => AuthFailure.emailAlreadyInUse,
      'invalid-email' => AuthFailure.invalidEmail,
      'weak-password' => AuthFailure.weakPassword,
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => AuthFailure.wrongCredentials,
      'too-many-requests' => AuthFailure.tooManyRequests,
      'network-request-failed' => AuthFailure.network,
      _ => AuthFailure.unknown,
    };
  }
}
