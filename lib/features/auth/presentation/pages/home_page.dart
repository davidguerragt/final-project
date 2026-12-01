import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations_context.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_failure_message.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = context.l10n;
    final authState = ref.watch(authStateProvider);
    final userEmail = authState.when(
      data: (user) => user?.email ?? '',
      loading: () => localizations.loading,
      error: (error, stackTrace) => localizations.genericAuthError,
    );
    final isSubmitting = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(localizations.appTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                localizations.welcome,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(userEmail),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: isSubmitting
                    ? null
                    : () async {
                        final failure = await ref
                            .read(authControllerProvider.notifier)
                            .signOut();
                        if (!context.mounted || failure == null) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(authFailureMessage(context, failure)),
                          ),
                        );
                      },
                child: isSubmitting
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(localizations.signOut),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
