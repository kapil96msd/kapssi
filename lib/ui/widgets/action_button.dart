import 'package:flutter/material.dart';
import '../../../theme/app_button_styles.dart';

class ActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isDarkMode;
  final bool isLoading;
  final Color accentColor;
  final String label;
  final IconData icon;

  const ActionButton({
    super.key,
    required this.onPressed,
    required this.isDarkMode,
    required this.isLoading,
    required this.accentColor,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: AppButtonStyles.primary(accentColor, isDark: isDarkMode),
    );
  }
}
