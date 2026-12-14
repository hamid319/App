import 'package:flutter/material.dart';
import 'app_icon.dart';
import '../../core/constants/sizes.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppIconData? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    // Orange pill with an ink rim from AppTheme; colours only when given.
    final button = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: textColor,
        padding: const EdgeInsets.symmetric(
            vertical: AppSizes.space16, horizontal: AppSizes.space24),
      ),
      child: isLoading
          ? SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator.adaptive(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(
                    textColor ?? Theme.of(context).colorScheme.onSurface),
              ),
            )
          : icon != null
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppIcon(icon!, size: 20),
                    const SizedBox(width: AppSizes.space8),
                    Text(label),
                  ],
                )
              : Text(label),
    );

    if (width != null) {
      return SizedBox(width: width, child: button);
    }

    return button;
  }
}
