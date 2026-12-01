import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/optio_logo.dart';
import '../../../../l10n/app_localizations_context.dart';
import '../../domain/entities/auth_user.dart';
import '../providers/auth_providers.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  static const _minimumVisibleDuration = Duration(milliseconds: 1100);

  late Future<void> _minimumDuration;
  bool _navigationScheduled = false;

  @override
  void initState() {
    super.initState();
    _minimumDuration = Future<void>.delayed(_minimumVisibleDuration);
  }

  void _navigateAfterStartup(AuthUser? user) {
    if (!mounted || _navigationScheduled) {
      return;
    }

    _navigationScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.go(user == null ? '/sign-in' : '/home');
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final authState = ref.watch(authStateProvider);

    return FutureBuilder<void>(
      future: _minimumDuration,
      builder: (context, durationSnapshot) {
        final startupReady =
            durationSnapshot.connectionState == ConnectionState.done &&
            authState.hasValue &&
            !authState.isLoading &&
            !authState.hasError;
        if (startupReady) {
          _navigateAfterStartup(authState.value);
        }

        return Scaffold(
          backgroundColor: colorScheme.primary,
          body: IgnorePointer(
            ignoring: !authState.hasError,
            child: Semantics(
              label: context.l10n.splashLoading,
              child: SizedBox.expand(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.88, end: 1),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder: (context, scale, child) =>
                          Transform.scale(scale: scale, child: child),
                      child: const OptioLogo(),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Optio',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: colorScheme.onPrimary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                    ),
                    const SizedBox(height: 40),
                    SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                    if (authState.hasError) ...[
                      const SizedBox(height: 24),
                      Text(
                        context.l10n.splashError,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colorScheme.onPrimary),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () {
                          ref.invalidate(authStateProvider);
                          setState(() {
                            _navigationScheduled = false;
                            _minimumDuration = Future<void>.delayed(
                              _minimumVisibleDuration,
                            );
                          });
                        },
                        child: Text(
                          context.l10n.retry,
                          style: TextStyle(color: colorScheme.onPrimary),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
