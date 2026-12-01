import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations_context.dart';
import '../../domain/validators/auth_validators.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_failure_message.dart';
import '../widgets/auth_form_shell.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _errorMessage = null);

    final failure = await ref
        .read(authControllerProvider.notifier)
        .signIn(
          email: _emailController.text,
          password: _passwordController.text,
        );
    if (!mounted || failure == null) return;
    setState(() => _errorMessage = authFailureMessage(context, failure));
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.l10n;
    final isSubmitting = ref.watch(authControllerProvider);

    return AuthFormShell(
      title: localizations.signInTitle,
      subtitle: localizations.signInSubtitle,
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
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: localizations.email),
                validator: (value) => AuthValidators.isEmailValid(value ?? '')
                    ? null
                    : localizations.invalidEmail,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(labelText: localizations.password),
                validator: (value) => (value ?? '').isNotEmpty
                    ? null
                    : localizations.requiredField,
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
                    : Text(localizations.signIn),
              ),
              TextButton(
                onPressed: () => context.go('/forgot-password'),
                child: Text(localizations.forgotPassword),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => context.go('/sign-up'),
                child: Text(localizations.createAccount),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
