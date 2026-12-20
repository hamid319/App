import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';
import '../widgets/auth_header.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// Login and register on one screen: switching keeps the green header and
/// lets it flow (see [AuthHeader]) while the form below cross-fades.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.register = false});

  /// Opens on the register form (`/register`) instead of login.
  final bool register;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late bool _register = widget.register;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reduce = MediaQuery.disableAnimationsOf(context);
    void toggle() {
      FocusScope.of(context).unfocus();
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
                side: _register ? 1 : 0,
                title: _register ? l10n.registerHeadline : l10n.loginHeadline,
                subtitle:
                    _register ? l10n.registerSubtitle : l10n.loginSubtitle,
              ),
              AuthSheet(
                child: AnimatedSize(
                  duration: reduce ? Duration.zero : AuthHeader.duration,
                  curve: AuthHeader.curve,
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
                      children: [...previous, if (current != null) current],
                    ),
                    child: _register
                        ? RegisterForm(
                            key: const ValueKey('register'), onLogin: toggle)
                        : LoginForm(
                            key: const ValueKey('login'), onRegister: toggle),
                  ),
                ),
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
        padding: const EdgeInsets.fromLTRB(AppSizes.space24, AppSizes.space24,
            AppSizes.space24, AppSizes.space24),
        child: SafeArea(top: false, child: child),
      ),
    );
  }
}
