// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'finance_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FinanceAccount _$FinanceAccountFromJson(Map<String, dynamic> json) =>
    _FinanceAccount(
      id: json['id'] as String,
      name: json['name'] as String,
      type: $enumDecode(_$FinanceAccountTypeEnumMap, json['type']),
      initialBalanceMinorUnits: (json['initialBalanceMinorUnits'] as num)
          .toInt(),
      bankName: json['bankName'] as String?,
    );

Map<String, dynamic> _$FinanceAccountToJson(_FinanceAccount instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': _$FinanceAccountTypeEnumMap[instance.type]!,
      'initialBalanceMinorUnits': instance.initialBalanceMinorUnits,
      'bankName': instance.bankName,
    };

const _$FinanceAccountTypeEnumMap = {
  FinanceAccountType.cash: 'cash',
  FinanceAccountType.bank: 'bank',
};

_FinanceCategory _$FinanceCategoryFromJson(Map<String, dynamic> json) =>
    _FinanceCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
    );

Map<String, dynamic> _$FinanceCategoryToJson(_FinanceCategory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
    };

_FinanceTransaction _$FinanceTransactionFromJson(Map<String, dynamic> json) =>
    _FinanceTransaction(
      id: json['id'] as String,
      accountId: json['accountId'] as String,
      categoryId: json['categoryId'] as String,
      type: $enumDecode(_$FinanceTransactionTypeEnumMap, json['type']),
      amountMinorUnits: (json['amountMinorUnits'] as num).toInt(),
      date: DateTime.parse(json['date'] as String),
      description: json['description'] as String? ?? '',
    );

Map<String, dynamic> _$FinanceTransactionToJson(_FinanceTransaction instance) =>
    <String, dynamic>{
      'id': instance.id,
      'accountId': instance.accountId,
      'categoryId': instance.categoryId,
      'type': _$FinanceTransactionTypeEnumMap[instance.type]!,
      'amountMinorUnits': instance.amountMinorUnits,
      'date': instance.date.toIso8601String(),
      'description': instance.description,
    };

const _$FinanceTransactionTypeEnumMap = {
  FinanceTransactionType.income: 'income',
  FinanceTransactionType.expense: 'expense',
};

_FinanceBudget _$FinanceBudgetFromJson(Map<String, dynamic> json) =>
    _FinanceBudget(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      limitMinorUnits: (json['limitMinorUnits'] as num).toInt(),
      period: $enumDecode(_$FinanceBudgetPeriodEnumMap, json['period']),
    );

Map<String, dynamic> _$FinanceBudgetToJson(_FinanceBudget instance) =>
    <String, dynamic>{
      'id': instance.id,
      'categoryId': instance.categoryId,
      'limitMinorUnits': instance.limitMinorUnits,
      'period': _$FinanceBudgetPeriodEnumMap[instance.period]!,
    };

const _$FinanceBudgetPeriodEnumMap = {
  FinanceBudgetPeriod.weekly: 'weekly',
  FinanceBudgetPeriod.monthly: 'monthly',
  FinanceBudgetPeriod.yearly: 'yearly',
};

_FinanceSnapshot _$FinanceSnapshotFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['schemaVersion'],
    disallowNullValues: const ['schemaVersion'],
  );
  return _FinanceSnapshot(
    schemaVersion: json['schemaVersion'] == null
        ? 1
        : _decodeFinanceSchemaVersion(json['schemaVersion']),
    accounts:
        (json['accounts'] as List<dynamic>?)
            ?.map((e) => FinanceAccount.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [],
    categories:
        (json['categories'] as List<dynamic>?)
            ?.map((e) => FinanceCategory.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [],
    transactions:
        (json['transactions'] as List<dynamic>?)
            ?.map((e) => FinanceTransaction.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [],
    budgets:
        (json['budgets'] as List<dynamic>?)
            ?.map((e) => FinanceBudget.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [],
  );
}

Map<String, dynamic> _$FinanceSnapshotToJson(_FinanceSnapshot instance) =>
    <String, dynamic>{
      'schemaVersion': instance.schemaVersion,
      'accounts': instance.accounts,
      'categories': instance.categories,
      'transactions': instance.transactions,
      'budgets': instance.budgets,
    };
