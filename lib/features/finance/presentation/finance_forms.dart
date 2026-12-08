import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations_context.dart';
import '../domain/finance_id.dart';
import '../domain/finance_models.dart';
import 'finance_widgets.dart';

const _availableBanks = [
  'Banco Agromercantil',
  'Banco Industrial',
  'Banrural',
  'Banco G&T Continental',
  'BAC',
  'Bantrab',
  'Banco Promerica',
  'Otro',
];

Future<FinanceAccount?> showAccountEditor(
  BuildContext context, {
  FinanceAccount? account,
}) {
  return showDialog<FinanceAccount>(
    context: context,
    builder: (context) => _AccountEditor(account: account),
  );
}

class _AccountEditor extends StatefulWidget {
  const _AccountEditor({this.account});

  final FinanceAccount? account;

  @override
  State<_AccountEditor> createState() => _AccountEditorState();
}

class _AccountEditorState extends State<_AccountEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _balanceController;
  late FinanceAccountType _type;
  String? _bankName;

  @override
  void initState() {
    super.initState();
    final account = widget.account;
    _nameController = TextEditingController(text: account?.name ?? '');
    _balanceController = TextEditingController(
      text: account == null
          ? '0'
          : (account.initialBalanceMinorUnits / 100).toStringAsFixed(2),
    );
    _type = account?.type ?? FinanceAccountType.cash;
    _bankName = account?.bankName;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final balance = _parseNonNegativeAmount(_balanceController.text);
    if (balance == null) return;

    Navigator.pop(
      context,
      FinanceAccount(
        id: widget.account?.id ?? newFinanceId(),
        name: _nameController.text.trim(),
        type: _type,
        initialBalanceMinorUnits: balance,
        bankName: _type == FinanceAccountType.bank ? _bankName : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(
        widget.account == null
            ? localizations.addAccount
            : localizations.editAccount,
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: localizations.accountName,
                ),
                textCapitalization: TextCapitalization.sentences,
                validator: _requiredValidator(context),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<FinanceAccountType>(
                initialValue: _type,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: localizations.accountType,
                ),
                items: [
                  DropdownMenuItem(
                    value: FinanceAccountType.cash,
                    child: Text(localizations.cashAccount),
                  ),
                  DropdownMenuItem(
                    value: FinanceAccountType.bank,
                    child: Text(localizations.bankAccount),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _type = value);
                },
              ),
              if (_type == FinanceAccountType.bank) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _availableBanks.contains(_bankName)
                      ? _bankName
                      : null,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: localizations.bankName,
                  ),
                  hint: Text(localizations.chooseBank),
                  items: _availableBanks
                      .map(
                        (bank) =>
                            DropdownMenuItem(value: bank, child: Text(bank)),
                      )
                      .toList(),
                  validator: (value) =>
                      value == null ? localizations.bankRequired : null,
                  onChanged: (value) => setState(() => _bankName = value),
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _balanceController,
                decoration: InputDecoration(
                  labelText: localizations.openingBalance,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if (_parseNonNegativeAmount(value ?? '') == null) {
                    return localizations.balanceMustBeNonNegative;
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: _formActions(context, _save),
    );
  }
}

Future<FinanceCategory?> showCategoryEditor(
  BuildContext context, {
  FinanceCategory? category,
}) {
  return showDialog<FinanceCategory>(
    context: context,
    builder: (context) => _CategoryEditor(category: category),
  );
}

class _CategoryEditor extends StatefulWidget {
  const _CategoryEditor({this.category});

  final FinanceCategory? category;

  @override
  State<_CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends State<_CategoryEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.category?.description ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(
        widget.category == null
            ? localizations.addCategory
            : localizations.editCategory,
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: localizations.categoryName,
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: _requiredValidator(context),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(labelText: localizations.description),
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              maxLength: 200,
            ),
          ],
        ),
      ),
      actions: _formActions(context, () {
        if (!_formKey.currentState!.validate()) return;
        Navigator.pop(
          context,
          FinanceCategory(
            id: widget.category?.id ?? newFinanceId(),
            name: _nameController.text.trim(),
            description: _descriptionController.text.trim(),
          ),
        );
      }),
    );
  }
}

Future<FinanceTransaction?> showTransactionEditor(
  BuildContext context, {
  required List<FinanceAccount> accounts,
  required List<FinanceCategory> categories,
  FinanceTransaction? transaction,
}) {
  return showDialog<FinanceTransaction>(
    context: context,
    builder: (context) => _TransactionEditor(
      accounts: accounts,
      categories: categories,
      transaction: transaction,
    ),
  );
}

class _TransactionEditor extends StatefulWidget {
  const _TransactionEditor({
    required this.accounts,
    required this.categories,
    this.transaction,
  });

  final List<FinanceAccount> accounts;
  final List<FinanceCategory> categories;
  final FinanceTransaction? transaction;

  @override
  State<_TransactionEditor> createState() => _TransactionEditorState();
}

class _TransactionEditorState extends State<_TransactionEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;
  late String? _accountId;
  late String? _categoryId;
  late FinanceTransactionType _type;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    _amountController = TextEditingController(
      text: transaction == null
          ? ''
          : (transaction.amountMinorUnits / 100).toStringAsFixed(2),
    );
    _descriptionController = TextEditingController(
      text: transaction?.description ?? '',
    );
    _accountId =
        transaction != null &&
            widget.accounts.any(
              (account) => account.id == transaction.accountId,
            )
        ? transaction.accountId
        : _firstAccountId(widget.accounts);
    _categoryId =
        transaction != null &&
            widget.categories.any(
              (category) => category.id == transaction.categoryId,
            )
        ? transaction.categoryId
        : _firstCategoryId(widget.categories);
    _type = transaction?.type ?? FinanceTransactionType.expense;
    _date = transaction?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate() ||
        _accountId == null ||
        _categoryId == null) {
      return;
    }
    final amount = parsePositiveAmount(_amountController.text);
    if (amount == null) return;

    Navigator.pop(
      context,
      FinanceTransaction(
        id: widget.transaction?.id ?? newFinanceId(),
        accountId: _accountId!,
        categoryId: _categoryId!,
        type: _type,
        amountMinorUnits: amount,
        date: _date,
        description: _descriptionController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    return AlertDialog(
      scrollable: true,
      title: Text(
        widget.transaction == null
            ? localizations.addTransaction
            : localizations.editTransaction,
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<FinanceTransactionType>(
                initialValue: _type,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: localizations.transactionType,
                ),
                items: [
                  DropdownMenuItem(
                    value: FinanceTransactionType.expense,
                    child: Text(localizations.expense),
                  ),
                  DropdownMenuItem(
                    value: FinanceTransactionType.income,
                    child: Text(localizations.income),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _type = value);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _accountId,
                isExpanded: true,
                decoration: InputDecoration(labelText: localizations.account),
                hint: Text(localizations.chooseAccount),
                items: widget.accounts
                    .map(
                      (account) => DropdownMenuItem(
                        value: account.id,
                        child: Text(account.name),
                      ),
                    )
                    .toList(),
                validator: (value) =>
                    value == null ? localizations.selectAccount : null,
                onChanged: (value) => setState(() => _accountId = value),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _categoryId,
                isExpanded: true,
                decoration: InputDecoration(labelText: localizations.category),
                hint: Text(localizations.chooseCategory),
                items: widget.categories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category.id,
                        child: Text(category.name),
                      ),
                    )
                    .toList(),
                validator: (value) =>
                    value == null ? localizations.selectCategory : null,
                onChanged: (value) => setState(() => _categoryId = value),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(labelText: localizations.amount),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) => parsePositiveAmount(value ?? '') == null
                    ? localizations.amountMustBePositive
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: localizations.transactionDescriptionHint,
                ),
                maxLength: 120,
              ),
              const SizedBox(height: 4),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(localizations.transactionDate),
                subtitle: Text(DateFormat.yMMMd(locale).format(_date)),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final selectedDate = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (selectedDate != null) {
                    setState(() => _date = selectedDate);
                  }
                },
              ),
            ],
          ),
        ),
      ),
      actions: _formActions(context, _save),
    );
  }
}

Future<FinanceBudget?> showBudgetEditor(
  BuildContext context, {
  required List<FinanceCategory> categories,
  FinanceBudget? budget,
}) {
  return showDialog<FinanceBudget>(
    context: context,
    builder: (context) => _BudgetEditor(categories: categories, budget: budget),
  );
}

class _BudgetEditor extends StatefulWidget {
  const _BudgetEditor({required this.categories, this.budget});

  final List<FinanceCategory> categories;
  final FinanceBudget? budget;

  @override
  State<_BudgetEditor> createState() => _BudgetEditorState();
}

class _BudgetEditorState extends State<_BudgetEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late String? _categoryId;
  late FinanceBudgetPeriod _period;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.budget == null
          ? ''
          : (widget.budget!.limitMinorUnits / 100).toStringAsFixed(2),
    );
    _categoryId =
        widget.budget != null &&
            widget.categories.any(
              (category) => category.id == widget.budget!.categoryId,
            )
        ? widget.budget!.categoryId
        : _firstCategoryId(widget.categories);
    _period = widget.budget?.period ?? FinanceBudgetPeriod.monthly;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate() || _categoryId == null) return;
    final amount = parsePositiveAmount(_amountController.text);
    if (amount == null) return;

    Navigator.pop(
      context,
      FinanceBudget(
        id: widget.budget?.id ?? newFinanceId(),
        categoryId: _categoryId!,
        limitMinorUnits: amount,
        period: _period,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(
        widget.budget == null
            ? localizations.addBudget
            : localizations.editBudget,
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _categoryId,
              isExpanded: true,
              decoration: InputDecoration(labelText: localizations.category),
              hint: Text(localizations.chooseCategory),
              items: widget.categories
                  .map(
                    (category) => DropdownMenuItem(
                      value: category.id,
                      child: Text(category.name),
                    ),
                  )
                  .toList(),
              validator: (value) =>
                  value == null ? localizations.selectCategory : null,
              onChanged: (value) => setState(() => _categoryId = value),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amountController,
              decoration: InputDecoration(labelText: localizations.budgetLimit),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) => parsePositiveAmount(value ?? '') == null
                  ? localizations.amountMustBePositive
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<FinanceBudgetPeriod>(
              initialValue: _period,
              isExpanded: true,
              decoration: InputDecoration(labelText: localizations.period),
              items: FinanceBudgetPeriod.values
                  .map(
                    (period) => DropdownMenuItem(
                      value: period,
                      child: Text(budgetPeriodLabel(context, period.name)),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _period = value);
              },
            ),
          ],
        ),
      ),
      actions: _formActions(context, _save),
    );
  }
}

String? Function(String?) _requiredValidator(BuildContext context) {
  return (value) =>
      value == null || value.trim().isEmpty ? context.l10n.nameRequired : null;
}

List<Widget> _formActions(BuildContext context, VoidCallback save) {
  return [
    TextButton(
      onPressed: () => Navigator.pop(context),
      child: Text(context.l10n.cancel),
    ),
    FilledButton(onPressed: save, child: Text(context.l10n.save)),
  ];
}

String? _firstAccountId(List<FinanceAccount> items) =>
    items.isEmpty ? null : items.first.id;

String? _firstCategoryId(List<FinanceCategory> items) =>
    items.isEmpty ? null : items.first.id;

int? _parseNonNegativeAmount(String value) {
  final normalized = value.trim().replaceAll(',', '.');
  final amount = double.tryParse(normalized);
  if (amount == null || !amount.isFinite || amount < 0) return null;
  return (amount * 100).round();
}
