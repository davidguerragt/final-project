import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations_context.dart';
import '../../auth/domain/entities/auth_user.dart';
import '../../auth/domain/repositories/auth_repository.dart';
import '../../auth/domain/validators/auth_validators.dart';
import '../../auth/presentation/providers/auth_providers.dart';
import '../../auth/presentation/widgets/auth_failure_message.dart';
import 'profile_providers.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = context.l10n;
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.profile),
        leading: IconButton(
          tooltip: localizations.homeNav,
          onPressed: () => context.go('/home'),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: authState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(localizations.profileLoadError),
          ),
        ),
        data: (user) => user == null
            ? Center(child: Text(localizations.profileLoadError))
            : _ProfileContent(user: user),
      ),
    );
  }
}

class _ProfileContent extends ConsumerWidget {
  const _ProfileContent({required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = context.l10n;
    final localeState = ref.watch(preferredLocaleProvider);
    final deviceLanguage = Localizations.localeOf(context).languageCode;
    final selectedLanguage =
        localeState.asData?.value?.languageCode ??
        (deviceLanguage == 'es' ? 'es' : 'en');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(localizations.name),
                subtitle: Text(
                  user.displayName?.isNotEmpty == true
                      ? user.displayName!
                      : localizations.nameNotSet,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.email_outlined),
                title: Text(localizations.email),
                subtitle: Text(user.email),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        DropdownButtonFormField<String>(
          key: ValueKey(selectedLanguage),
          initialValue: selectedLanguage,
          isExpanded: true,
          decoration: InputDecoration(labelText: localizations.language),
          items: [
            DropdownMenuItem(value: 'es', child: Text(localizations.spanish)),
            DropdownMenuItem(value: 'en', child: Text(localizations.english)),
          ],
          onChanged: localeState.isLoading
              ? null
              : (languageCode) async {
                  if (languageCode == null) return;
                  await ref
                      .read(preferredLocaleProvider.notifier)
                      .setLanguage(languageCode);
                  if (!context.mounted) return;
                  if (ref.read(preferredLocaleProvider).hasError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(localizations.languageSaveError)),
                    );
                  }
                },
        ),
        if (localeState.hasError) ...[
          const SizedBox(height: 8),
          Text(
            localizations.languageSaveError,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () async {
            final emailVerificationSent = await showDialog<bool>(
              context: context,
              builder: (dialogContext) => _EditProfileDialog(
                user: user,
                onSave:
                    ({required displayName, required email, currentPassword}) =>
                        ref
                            .read(authControllerProvider.notifier)
                            .updateProfile(
                              displayName: displayName,
                              email: email,
                              currentPassword: currentPassword,
                            ),
              ),
            );
            if (emailVerificationSent == null || !context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  emailVerificationSent
                      ? localizations.emailVerificationSent
                      : localizations.profileUpdated,
                ),
              ),
            );
          },
          icon: const Icon(Icons.edit_outlined),
          label: Text(localizations.editProfile),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () async {
            final changed = await showDialog<bool>(
              context: context,
              builder: (dialogContext) => _ChangePasswordDialog(
                onSave: ({required currentPassword, required newPassword}) =>
                    ref
                        .read(authControllerProvider.notifier)
                        .changePassword(
                          currentPassword: currentPassword,
                          newPassword: newPassword,
                        ),
              ),
            );
            if (changed != true || !context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(localizations.passwordChanged)),
            );
          },
          icon: const Icon(Icons.lock_outline),
          label: Text(localizations.changePassword),
        ),
      ],
    );
  }
}

typedef _SaveProfile =
    Future<AuthFailure?> Function({
      required String displayName,
      required String email,
      String? currentPassword,
    });

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({required this.user, required this.onSave});

  final AuthUser user;
  final _SaveProfile onSave;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.user.displayName ?? '',
  );
  late final _emailController = TextEditingController(text: widget.user.email);
  final _currentPasswordController = TextEditingController();
  String? _errorMessage;
  bool _isSaving = false;

  bool get _emailChanged =>
      _emailController.text.trim().toLowerCase() !=
      widget.user.email.toLowerCase();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final failure = await widget.onSave(
      displayName: _nameController.text,
      email: _emailController.text,
      currentPassword: _emailChanged ? _currentPasswordController.text : null,
    );
    if (!mounted) return;
    if (failure != null) {
      setState(() {
        _isSaving = false;
        _errorMessage = authFailureMessage(context, failure);
      });
      return;
    }
    Navigator.of(context).pop(_emailChanged);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.l10n;

    return AlertDialog(
      scrollable: true,
      title: Text(localizations.editProfile),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: localizations.name),
                validator: (value) => value?.trim().isNotEmpty == true
                    ? null
                    : localizations.nameRequired,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: _emailChanged
                    ? TextInputAction.next
                    : TextInputAction.done,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: localizations.email),
                validator: (value) => AuthValidators.isEmailValid(value ?? '')
                    ? null
                    : localizations.invalidEmail,
              ),
              if (_emailChanged) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _currentPasswordController,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: localizations.currentPassword,
                  ),
                  validator: (value) => value?.isNotEmpty == true
                      ? null
                      : localizations.currentPasswordRequired,
                ),
              ],
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: Text(localizations.cancel),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _submit,
          child: _isSaving
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(localizations.save),
        ),
      ],
    );
  }
}

typedef _ChangePassword =
    Future<AuthFailure?> Function({
      required String currentPassword,
      required String newPassword,
    });

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog({required this.onSave});

  final _ChangePassword onSave;

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String? _errorMessage;
  bool _isSaving = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final failure = await widget.onSave(
      currentPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
    );
    if (!mounted) return;
    if (failure != null) {
      setState(() {
        _isSaving = false;
        _errorMessage = authFailureMessage(context, failure);
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.l10n;

    return AlertDialog(
      scrollable: true,
      title: Text(localizations.changePassword),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _currentPasswordController,
                obscureText: true,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: localizations.currentPassword,
                ),
                validator: (value) => value?.isNotEmpty == true
                    ? null
                    : localizations.currentPasswordRequired,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _newPasswordController,
                obscureText: true,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: localizations.newPassword,
                  helperText: localizations.passwordRequirements,
                ),
                validator: (value) =>
                    AuthValidators.isPasswordValid(value ?? '')
                    ? null
                    : localizations.passwordRequirements,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: true,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: localizations.confirmNewPassword,
                ),
                validator: (value) => value == _newPasswordController.text
                    ? null
                    : localizations.passwordsDoNotMatch,
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: Text(localizations.cancel),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _submit,
          child: _isSaving
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(localizations.save),
        ),
      ],
    );
  }
}
