import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_button_styles.dart';
import '../../providers/theme_provider.dart';
import '../view_models/login_view_model.dart';
import '../widgets/responsive_scaffold.dart'; // ✅ Import your wrapper

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeViewModelProvider);
    final isDarkMode = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);
    final accentColor = isDarkMode ? AppColors.darkAccent : AppColors.accent;
    final vm = ref.read(loginViewModelProvider);

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black : Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 🔝 Top Row (logo + theme toggle)
            Padding(
              padding: AppSpacing.horizontalMd.copyWith(top: 16, bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    height: 40,
                    child: Image.asset(
                      'assets/logo/logo.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Text('Logo', style: TextStyle(fontSize: 20));
                      },
                    ),
                  ),
                  IconButton(
                    tooltip: "Toggle Theme",
                    icon: Icon(
                      isDarkMode ? Icons.light_mode : Icons.dark_mode,
                      color: accentColor,
                    ),
                    onPressed: () {
                      ref.read(themeViewModelProvider.notifier).toggleTheme();
                    },
                  ),
                ],
              ),
            ),
            // 📱 Responsive layout area
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: ResponsiveScaffold(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppSpacing.xxl),
                        Text(
                          'Log in',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isDarkMode ? Colors.white : Colors.black,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.mail_outline),
                          label: const Text("Log in with Email"),
                          onPressed: () => vm.goToLoginEmail(context),
                          style: AppButtonStyles.outlined(accentColor),
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        const Text(
                          "No account yet?",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                        TextButton(
                          onPressed: () => vm.goToSignUp(context),
                          child: Text(
                            "Sign up",
                            style: TextStyle(color: accentColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
