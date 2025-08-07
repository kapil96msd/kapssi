import 'package:flutter/material.dart';

class AppButtonStyles {
  /// Primary filled button style
  static ButtonStyle primary(Color backgroundColor, {bool isDark = false}) {
    return ElevatedButton.styleFrom(
      backgroundColor: backgroundColor,
      foregroundColor: isDark ? Colors.black : Colors.white,
      iconColor: isDark ? Colors.black : Colors.white, // 👈 NEW: Ensures icon contrast
      textStyle: TextStyle(
        color: isDark ? Colors.black : Colors.white, // 👈 NEW: Text color
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      padding: const EdgeInsets.symmetric(vertical: 14),
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  /// Outlined button style
  static ButtonStyle outlined(Color color) {
    return OutlinedButton.styleFrom(
      foregroundColor: color,
      side: BorderSide(color: color),
      padding: const EdgeInsets.symmetric(vertical: 14),
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(fontSize: 16),
    );
  }
}
