import 'package:fpdart/fpdart.dart';

import 'finance_models.dart';

enum FinanceFailure {
  invalidAccount,
  invalidCategory,
  invalidTransaction,
  invalidTransactionReferences,
  invalidBudget,
  duplicateCategory,
  duplicateBudget,
  accountInUse,
  categoryInUse,
  budgetInUse,
  storageUnavailable,
  invalidStoredData,
  backendUnavailable,
  authenticationRequired,
  syncPending,
  syncRejected,
}

typedef FinanceResult<T> = Either<FinanceFailure, T>;

abstract interface class FinanceRepository {
  Future<FinanceResult<FinanceSnapshot>> load();

  Future<FinanceResult<FinanceSnapshot>> saveAccount(FinanceAccount account);

  Future<FinanceResult<FinanceSnapshot>> deleteAccount(String accountId);

  Future<FinanceResult<FinanceSnapshot>> saveCategory(FinanceCategory category);

  Future<FinanceResult<FinanceSnapshot>> deleteCategory(String categoryId);

  Future<FinanceResult<FinanceSnapshot>> saveTransaction(
    FinanceTransaction transaction,
  );

  Future<FinanceResult<FinanceSnapshot>> deleteTransaction(
    String transactionId,
  );

  Future<FinanceResult<FinanceSnapshot>> saveBudget(FinanceBudget budget);

  Future<FinanceResult<FinanceSnapshot>> deleteBudget(String budgetId);
}
