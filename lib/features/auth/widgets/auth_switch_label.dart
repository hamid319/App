import 'package:flutter/material.dart';

/// Emphasize the action after the question in the German and English copy.
class AuthSwitchLabel extends StatelessWidget {
  const AuthSwitchLabel(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) {
    final split = label.indexOf('?') + 1;
    return Text.rich(
        TextSpan(children: [
          TextSpan(
              text: label.substring(0, split),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
          TextSpan(
              text: label.substring(split),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.primary)),
        ]),
        textAlign: TextAlign.center);
  }
}
