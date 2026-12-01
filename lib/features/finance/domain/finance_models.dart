import 'package:freezed_annotation/freezed_annotation.dart';

part 'finance_models.freezed.dart';
part 'finance_models.g.dart';

enum FinanceAccountType { cash, bank }

enum FinanceTransactionType { income, expense }

enum FinanceBudgetPeriod { weekly, monthly, yearly }

@freezed
abstract class FinanceAccount with _$FinanceAccount {
  const factory FinanceAccount({
    required String id,
    required String name,
    required FinanceAccountType type,
    required int initialBalanceMinorUnits,
    String? bankName,
  }) = _FinanceAccount;

  factory FinanceAccount.fromJson(Map<String, dynamic> json) =>
      _$FinanceAccountFromJson(json);
}

@freezed
abstract class FinanceCategory with _$FinanceCategory {
  const factory FinanceCategory({
    required String id,
    required String name,
    required String description,
  }) = _FinanceCategory;

  factory FinanceCategory.fromJson(Map<String, dynamic> json) =>
      _$FinanceCategoryFromJson(json);
}

@freezed
abstract class FinanceTransaction with _$FinanceTransaction {
  const factory FinanceTransaction({
    required String id,
    required String accountId,
    required String categoryId,
    required FinanceTransactionType type,
    required int amountMinorUnits,
    required DateTime date,
    @Default('') String description,
  }) = _FinanceTransaction;

  factory FinanceTransaction.fromJson(Map<String, dynamic> json) =>
      _$FinanceTransactionFromJson(json);
}

@freezed
abstract class FinanceBudget with _$FinanceBudget {
  const factory FinanceBudget({
    required String id,
    required String categoryId,
    required int limitMinorUnits,
    required FinanceBudgetPeriod period,
  }) = _FinanceBudget;

  factory FinanceBudget.fromJson(Map<String, dynamic> json) =>
      _$FinanceBudgetFromJson(json);
}

@freezed
abstract class FinanceSnapshot with _$FinanceSnapshot {
  const FinanceSnapshot._();

  const factory FinanceSnapshot({
    // ignore: invalid_annotation_target
    @JsonKey(
      fromJson: _decodeFinanceSchemaVersion,
      required: true,
      disallowNullValue: true,
    )
    @Default(1)
    int schemaVersion,
    @Default([]) List<FinanceAccount> accounts,
    @Default([]) List<FinanceCategory> categories,
    @Default([]) List<FinanceTransaction> transactions,
    @Default([]) List<FinanceBudget> budgets,
  }) = _FinanceSnapshot;

  factory FinanceSnapshot.fromJson(Map<String, dynamic> json) =>
      _$FinanceSnapshotFromJson(json);

  static const empty = FinanceSnapshot();

  int get totalBalanceMinorUnits => accounts.fold<int>(
    0,
    (total, account) => total + accountBalanceMinorUnits(account.id),
  );

  int accountBalanceMinorUnits(String accountId) {
    FinanceAccount? account;
    for (final item in accounts) {
      if (item.id == accountId) {
        account = item;
        break;
      }
    }
    if (account == null) return 0;

    return transactions
        .where((transaction) => transaction.accountId == accountId)
        .fold<int>(account.initialBalanceMinorUnits, (balance, transaction) {
          return balance +
              (transaction.type == FinanceTransactionType.income
                  ? transaction.amountMinorUnits
                  : -transaction.amountMinorUnits);
        });
  }

  List<FinanceTransaction> get recentTransactions {
    final sorted = [...transactions]
      ..sort((first, second) => second.date.compareTo(first.date));
    return sorted;
  }
}

int _decodeFinanceSchemaVersion(Object? value) {
  if (value != 1) {
    throw const FormatException('Unsupported finance data version.');
  }
  return 1;
}

DateTime budgetPeriodStart(FinanceBudgetPeriod period, DateTime date) {
  return switch (period) {
    FinanceBudgetPeriod.weekly => DateTime(
      date.year,
      date.month,
      date.day - (date.weekday - DateTime.monday),
    ),
    FinanceBudgetPeriod.monthly => DateTime(date.year, date.month),
    FinanceBudgetPeriod.yearly => DateTime(date.year),
  };
}

class FinanceBudgetSummary {
  const FinanceBudgetSummary({
    required this.budget,
    required this.spentMinorUnits,
  });

  final FinanceBudget budget;
  final int spentMinorUnits;

  int get remainingMinorUnits => budget.limitMinorUnits - spentMinorUnits;

  double get progress =>
      (spentMinorUnits / budget.limitMinorUnits).clamp(0, 1).toDouble();

  bool get isOverLimit => spentMinorUnits > budget.limitMinorUnits;

  static FinanceBudgetSummary calculate(
    FinanceSnapshot snapshot,
    FinanceBudget budget,
    DateTime now,
  ) {
    final start = budgetPeriodStart(budget.period, now);
    final end = switch (budget.period) {
      FinanceBudgetPeriod.weekly => start.add(const Duration(days: 7)),
      FinanceBudgetPeriod.monthly => DateTime(start.year, start.month + 1),
      FinanceBudgetPeriod.yearly => DateTime(start.year + 1),
    };
    final spent = snapshot.transactions
        .where(
          (transaction) =>
              transaction.categoryId == budget.categoryId &&
              transaction.type == FinanceTransactionType.expense &&
              !transaction.date.isBefore(start) &&
              transaction.date.isBefore(end),
        )
        .fold<int>(
          0,
          (total, transaction) => total + transaction.amountMinorUnits,
        );

    return FinanceBudgetSummary(budget: budget, spentMinorUnits: spent);
  }
}
