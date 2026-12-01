import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../features/auth/domain/entities/auth_user.dart';

class AuthRouterRefresh extends ChangeNotifier {
  AuthRouterRefresh(Stream<AuthUser?> authStateChanges) {
    _subscription = authStateChanges.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthUser?> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
