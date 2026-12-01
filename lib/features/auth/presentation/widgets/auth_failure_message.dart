import 'package:flutter/widgets.dart';

import '../../../../l10n/app_localizations_context.dart';
import '../../domain/repositories/auth_repository.dart';

String authFailureMessage(BuildContext context, AuthFailure failure) {
  final localizations = context.l10n;

  return switch (failure) {
    AuthFailure.firebaseNotConfigured => localizations.firebaseNotConfigured,
    AuthFailure.emailAlreadyInUse => localizations.emailAlreadyInUse,
    AuthFailure.invalidEmail => localizations.invalidEmail,
    AuthFailure.weakPassword => localizations.weakPassword,
    AuthFailure.wrongCredentials => localizations.wrongCredentials,
    AuthFailure.tooManyRequests => localizations.tooManyRequests,
    AuthFailure.network => localizations.networkError,
    AuthFailure.unknown => localizations.genericAuthError,
  };
}
