import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../common/widgets/duck_moment.dart';
import '../../../app/account_entry.dart';
import '../logic/auth_controller.dart';
import '../widgets/auth_duck.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';
import '../widgets/auth_header.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// Login and register on one screen: switching keeps the green header and
/// lets it flow (see [AuthHeader]) while the form below cross-fades.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.register = false});

  /// Opens on the register form (`/register`) instead of login.
  final bool register;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  String _email = '';
  bool _private = false;
  bool _entered = false;
  void _focus(bool value) {
    if (mounted && _private != value) setState(() => _private = value);
  }

  late bool _register = widget.register;

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider, (_, next) {
      final user = next.asData?.value;
      if (user == null || user.isAnonymous || _entered) return;
      _entered = true;
      if (_register && !MediaQuery.disableAnimationsOf(context)) {
        final welcome = OverlayEntry(
            builder: (_) => const IgnorePointer(
                child: SafeArea(
                    child: Align(
                        alignment: Alignment.topCenter,
                        child: SizedBox.square(
                            dimension: 128,
                            child: AuthDuck(mood: DuckMood.hop))))));
        Overlay.of(context, rootOverlay: true).insert(welcome);
        Future.delayed(const Duration(milliseconds: 1400), () {
          welcome.remove();
          welcome.dispose();
        });
      }
      finishAccountEntry(context);
    });
    final l10n = context.l10n;
    final reduce = MediaQuery.disableAnimationsOf(context);
    void toggle() {
      if (ref.read(authControllerProvider).isLoading) return;
      FocusScope.of(context).unfocus();
      _private = false;
      setState(() => _register = !_register);
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        // Scrollable so the keyboard cannot push the form off a small screen.
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthHeader(
                mark: AuthDuck(
                    mood: _register ? DuckMood.hop : DuckMood.wave,
                    passport: _register,
                    private: _private),
                side: _register ? 1 : 0,
                title: _register ? l10n.registerHeadline : l10n.loginHeadline,
                subtitle:
                    _register ? l10n.registerSubtitle : l10n.loginSubtitle,
              ),
              AuthSheet(
                child: Theme(
                    data: _formTheme(context),
                    child: authResize(
                      context,
                      alignment: Alignment.topCenter,
                      child: AnimatedSwitcher(
                        duration: reduce ? Duration.zero : AuthHeader.duration,
                        switchInCurve:
                            const Interval(0.35, 1, curve: Curves.easeOut),
                        switchOutCurve:
                            const Interval(0.65, 1, curve: Curves.easeIn),
                        // The new form rises in as the head moves.
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween(
                              begin: const Offset(0, 0.06),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        layoutBuilder: (current, previous) => Stack(
                          alignment: Alignment.topCenter,
                          children: [
                            for (final old in previous)
                              IgnorePointer(
                                  child: ExcludeSemantics(child: old)),
                            if (current != null) current
                          ],
                        ),
                        child: _register
                            ? RegisterForm(
                                initialEmail: _email,
                                onEmail: (v) => _email = v,
                                onPasswordFocus: _focus,
                                key: const ValueKey('register'),
                                onLogin: toggle)
                            : LoginForm(
                                initialEmail: _email,
                                onEmail: (v) => _email = v,
                                onPasswordFocus: _focus,
                                key: const ValueKey('login'),
                                onRegister: toggle),
                      ),
                    )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The page-coloured sheet with rounded top corners that overlaps the
/// header's waves.
class AuthSheet extends StatelessWidget {
  const AuthSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -AuthHeader.sheetOverlap),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppSizes.radiusLg)),
        ),
        padding: const EdgeInsets.fromLTRB(AppSizes.screenEdge,
            AppSizes.space24, AppSizes.screenEdge, AppSizes.space24),
        child: SafeArea(top: false, child: child),
      ),
    );
  }
}

ThemeData _formTheme(BuildContext context) {
  final theme = Theme.of(context);
  return theme.copyWith(
      inputDecorationTheme:
          theme.inputDecorationTheme.copyWith(errorMaxLines: 4));
}
