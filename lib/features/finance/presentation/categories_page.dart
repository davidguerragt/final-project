import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations_context.dart';
import '../domain/finance_models.dart';
import 'finance_forms.dart';
import 'finance_providers.dart';
import 'finance_widgets.dart';

class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(financeSnapshotProvider);
    final saving = ref.watch(financeControllerProvider);
    final localizations = context.l10n;

    return FinanceScaffold(
      title: localizations.categories,
      section: FinanceSection.categories,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: saving ? null : () => _editCategory(context, ref),
        icon: const Icon(Icons.add),
        label: Text(localizations.addCategory),
      ),
      body: snapshot.when(
        loading: () => const FinanceLoadingView(),
        error: (error, stackTrace) => FinanceErrorView(
          message: error is FinanceLoadException
              ? financeFailureMessage(context, error.failure)
              : localizations.financeStorageError,
        ),
        data: (data) {
          if (data.categories.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  localizations.emptyCategories,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              for (final category in data.categories)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.category_outlined),
                    title: Text(category.name),
                    subtitle: category.description.isEmpty
                        ? null
                        : Text(category.description),
                    trailing: PopupMenuButton<String>(
                      tooltip: localizations.edit,
                      onSelected: (action) async {
                        if (action == 'edit') {
                          await _editCategory(context, ref, category: category);
                        } else if (action == 'delete') {
                          await _deleteCategory(context, ref, category);
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text(localizations.edit),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(localizations.delete),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _editCategory(
    BuildContext context,
    WidgetRef ref, {
    FinanceCategory? category,
  }) async {
    final updated = await showCategoryEditor(context, category: category);
    if (updated == null || !context.mounted) return;
    final failure = await ref
        .read(financeControllerProvider.notifier)
        .saveCategory(updated);
    if (context.mounted && failure != null) {
      showFinanceFailure(context, failure);
    }
  }

  Future<void> _deleteCategory(
    BuildContext context,
    WidgetRef ref,
    FinanceCategory category,
  ) async {
    if (!await confirmFinanceDelete(context) || !context.mounted) return;
    final failure = await ref
        .read(financeControllerProvider.notifier)
        .deleteCategory(category.id);
    if (context.mounted && failure != null) {
      showFinanceFailure(context, failure);
    }
  }
}
