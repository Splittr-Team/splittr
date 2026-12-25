import 'package:flutter/material.dart';
import 'package:sky_design_system/sky_design_system.dart' show AppButton;
import 'package:splittr/utils/extensions/l10n_extensions.dart';

class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({
    required this.onPressed,
    this.isPrimary = false,
    super.key,
  });

  final VoidCallback onPressed;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    if (isPrimary) {
      return AppButton.primary(
        text: context.strings.google,
        icon: Icons.g_mobiledata,
        onPressed: onPressed,
      );
    }

    return AppButton.outlined(
      text: context.strings.google,
      icon: Icons.g_mobiledata,
      onPressed: onPressed,
    );
  }
}
