import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations_context.dart';
import '../../domain/validators/auth_validators.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_failure_message.dart';
import '../widgets/auth_form_shell.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _errorMessage = null);

    final failure = await ref
        .read(authControllerProvider.notifier)
        .sendPasswordResetEmail(email: _emailController.text);
    if (!mounted) return;

    if (failure != null) {
      setState(() => _errorMessage = authFailureMessage(context, failure));
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.resetEmailSent)));
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.l10n;
    final isSubmitting = ref.watch(authControllerProvider);

    return AuthFormShell(
      title: localizations.forgotPassword,
      subtitle: localizations.resetPasswordSubtitle,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(labelText: localizations.email),
                validator: (value) => AuthValidators.isEmailValid(value ?? '')
                    ? null
                    : localizations.invalidEmail,
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: isSubmitting ? null : _submit,
                child: isSubmitting
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(localizations.sendResetLink),
              ),
              TextButton(
                onPressed: () => context.go('/sign-in'),
                child: Text(localizations.backToSignIn),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
