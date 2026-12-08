import 'package:final_project/core/app.dart';
import 'package:final_project/features/auth/domain/entities/auth_user.dart';
import 'package:final_project/features/auth/domain/repositories/auth_repository.dart';
import 'package:final_project/features/auth/presentation/providers/auth_providers.dart';
import 'package:final_project/features/finance/data/secure_finance_repository.dart';
import 'package:final_project/features/finance/domain/finance_models.dart';
import 'package:final_project/features/finance/presentation/finance_providers.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'saves a transaction after refreshing stale account and category IDs',
    (tester) async {
      final store = _MemoryFinanceStore();
      final repository = SecureFinanceRepository(
        userId: 'user-id',
        store: store,
      );
      const oldAccount = FinanceAccount(
        id: 'cash-old',
        name: 'Cash',
        type: FinanceAccountType.cash,
        initialBalanceMinorUnits: 0,
      );
      const oldCategory = FinanceCategory(
        id: 'food-old',
        name: 'Food',
        description: '',
      );
      expect((await repository.saveAccount(oldAccount)).isRight(), isTrue);
      expect((await repository.saveCategory(oldCategory)).isRight(), isTrue);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(
              const _FakeAuthRepository(),
            ),
            financeRepositoryProvider.overrideWithValue(repository),
          ],
          child: const FinalProjectApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(Icons.receipt_long_outlined),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create transaction'));
      await tester.pumpAndSettle();

      expect((await repository.deleteAccount(oldAccount.id)).isRight(), isTrue);
      expect(
        (await repository.deleteCategory(oldCategory.id)).isRight(),
        isTrue,
      );
      const currentAccount = FinanceAccount(
        id: 'cash-current',
        name: 'Cash',
        type: FinanceAccountType.cash,
        initialBalanceMinorUnits: 0,
      );
      const currentCategory = FinanceCategory(
        id: 'food-current',
        name: 'Food',
        description: '',
      );
      expect((await repository.saveAccount(currentAccount)).isRight(), isTrue);
      expect(
        (await repository.saveCategory(currentCategory)).isRight(),
        isTrue,
      );

      await tester.enterText(find.byType(TextFormField).first, '25.50');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final saved = await repository.load();
      final transaction = saved.fold(
        (failure) => fail('Unexpected repository failure: $failure'),
        (snapshot) => snapshot.transactions.single,
      );
      expect(transaction.accountId, currentAccount.id);
      expect(transaction.categoryId, currentCategory.id);
      expect(transaction.amountMinorUnits, 2550);
    },
  );

  testWidgets('auth forms fit when every field receives keyboard focus', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 600);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            const _SignedOutAuthRepository(),
          ),
        ],
        child: const FinalProjectApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    tester.view.viewInsets = const FakeViewPadding(bottom: 350);
    await tester.pumpAndSettle();
    await _focusEveryTextField(tester);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 350);
    await tester.pumpAndSettle();
    await _focusEveryTextField(tester);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Back to sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot your password?'));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 350);
    await tester.pumpAndSettle();
    await _focusEveryTextField(tester);
  });

  testWidgets('all finance and profile editors fit when keyboard is open', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 600);

    final store = _MemoryFinanceStore();
    final repository = SecureFinanceRepository(userId: 'user-id', store: store);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(const _FakeAuthRepository()),
          financeRepositoryProvider.overrideWithValue(repository),
        ],
        child: const FinalProjectApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump();
    await tester.pump();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.category_outlined),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create category'));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 350);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Food');
    await tester.enterText(find.byType(TextFormField).at(1), 'Meals');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Food'), findsOneWidget);
    final saved = await repository.load();
    expect(
      saved.fold((failure) => <FinanceCategory>[], (data) => data.categories),
      hasLength(1),
    );

    tester.view.physicalSize = const Size(800, 800);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.pie_chart_outline),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create budget'));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 500);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final budgetAmountField = find.byType(TextFormField);
    await tester.ensureVisible(budgetAmountField);
    await tester.tap(budgetAmountField);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(400, 600);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.account_balance_wallet_outlined),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 350);
    await tester.pumpAndSettle();
    await _focusEveryTextField(tester);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Cash account');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.receipt_long_outlined),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create transaction'));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 350);
    await tester.pumpAndSettle();
    await _focusEveryTextField(tester);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 350);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'updated@example.com',
    );
    await tester.pumpAndSettle();
    await _focusEveryTextField(tester);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 350);
    await tester.pumpAndSettle();
    await _focusEveryTextField(tester);
  });
}

Future<void> _focusEveryTextField(WidgetTester tester) async {
  final fields = find.byType(TextFormField);
  final fieldCount = fields.evaluate().length;

  for (var index = 0; index < fieldCount; index++) {
    final field = fields.at(index);
    await tester.ensureVisible(field);
    await tester.tap(field);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }
}

class _MemoryFinanceStore implements FinanceKeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}

class _FakeAuthRepository implements AuthRepository {
  const _FakeAuthRepository();

  static const _user = AuthUser(id: 'user-id', email: 'person@example.com');

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> get authStateChanges => Stream.value(_user);

  @override
  Future<Either<AuthFailure, AuthUser>> signIn({
    required String email,
    required String password,
  }) async => const Right(_user);

  @override
  Future<Either<AuthFailure, AuthUser>> signUp({
    required String email,
    required String password,
  }) async => const Right(_user);

  @override
  Future<Either<AuthFailure, Unit>> sendPasswordResetEmail({
    required String email,
  }) async => const Right(unit);

  @override
  Future<Either<AuthFailure, AuthUser>> updateProfile({
    required String displayName,
    required String email,
    String? currentPassword,
  }) async => const Right(_user);

  @override
  Future<Either<AuthFailure, Unit>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async => const Right(unit);

  @override
  Future<Either<AuthFailure, Unit>> signOut() async => const Right(unit);
}

class _SignedOutAuthRepository extends _FakeAuthRepository {
  const _SignedOutAuthRepository();

  @override
  AuthUser? get currentUser => null;

  @override
  Stream<AuthUser?> get authStateChanges => Stream.value(null);
}
