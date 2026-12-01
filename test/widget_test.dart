import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/core/app.dart';
import 'package:final_project/features/auth/domain/entities/auth_user.dart';
import 'package:final_project/features/auth/domain/repositories/auth_repository.dart';
import 'package:final_project/features/auth/presentation/pages/home_page.dart';
import 'package:final_project/features/auth/presentation/pages/splash_page.dart';
import 'package:final_project/features/auth/presentation/pages/sign_in_page.dart';
import 'package:final_project/features/auth/presentation/pages/sign_up_page.dart';
import 'package:final_project/features/auth/presentation/providers/auth_providers.dart';
import 'package:fpdart/fpdart.dart';

void main() {
  testWidgets('shows the splash before navigating to sign in', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FinalProjectApp()));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(SplashPage), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    await tester.pump();

    expect(find.byType(SignInPage), findsOneWidget);
  });

  testWidgets('starts on the sign-in screen', (tester) async {
    await _pumpStartup(tester);

    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('restores an authenticated session after the splash', (
    tester,
  ) async {
    const user = AuthUser(id: 'user-id', email: 'person@example.com');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository(user)),
        ],
        child: const FinalProjectApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump();
    await tester.pump();

    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('opens the account registration screen', (tester) async {
    await _pumpStartup(tester);
    await tester.tap(find.byType(OutlinedButton));
    await tester.pumpAndSettle();

    expect(find.byType(SignUpPage), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(3));
  });
}

Future<void> _pumpStartup(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: FinalProjectApp()));
  await tester.pump(const Duration(milliseconds: 1200));
  await tester.pump();
  await tester.pump();
}

class _FakeAuthRepository implements AuthRepository {
  const _FakeAuthRepository(this._user);

  final AuthUser _user;

  @override
  AuthUser get currentUser => _user;

  @override
  Stream<AuthUser?> get authStateChanges => Stream.value(_user);

  @override
  Future<Either<AuthFailure, AuthUser>> signIn({
    required String email,
    required String password,
  }) async => Right(_user);

  @override
  Future<Either<AuthFailure, AuthUser>> signUp({
    required String email,
    required String password,
  }) async => Right(_user);

  @override
  Future<Either<AuthFailure, Unit>> sendPasswordResetEmail({
    required String email,
  }) async => const Right(unit);

  @override
  Future<Either<AuthFailure, Unit>> signOut() async => const Right(unit);
}
