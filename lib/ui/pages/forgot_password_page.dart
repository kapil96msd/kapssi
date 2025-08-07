import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_button_styles.dart';
import '../../../providers/theme_provider.dart';
import '../view_models/forgot_password_view_model.dart';
import '../widgets/form/app_form_field.dart';
import '../widgets/responsive_scaffold.dart'; // ✅ Add this

class ResetPasswordPage extends ConsumerStatefulWidget {
  final String? prefilledEmail;

  const ResetPasswordPage({super.key, this.prefilledEmail});

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController emailController;

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController(text: widget.prefilledEmail ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(resetPasswordViewModelProvider);
    final isLoading = state.isLoading;
    final notifier = ref.read(resetPasswordViewModelProvider.notifier);

    ref.listen(resetPasswordViewModelProvider, (previous, next) {
      if (next.snackbarMessage != null &&
          next.snackbarMessage != previous?.snackbarMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.snackbarMessage!)),
        );
        notifier.clearSnackbar();
      }
    });

    final themeMode = ref.watch(themeViewModelProvider);
    final isDarkMode = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);
    final accentColor = isDarkMode ? AppColors.darkAccent : AppColors.accent;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black : Colors.white,
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.horizontalMd.copyWith(top: 16, bottom: 16),
          child: Column(
            children: [
              // 🔝 Top bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => context.go('/login'),
                    child: SizedBox(
                      height: 40,
                      child: Image.asset(
                        'assets/logo/logo.png',
                        errorBuilder: (_, __, ___) => const Text('Logo'),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      isDarkMode ? Icons.light_mode : Icons.dark_mode,
                      color: accentColor,
                    ),
                    onPressed: () =>
                        ref.read(themeViewModelProvider.notifier).toggleTheme(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // 📱 Responsive form area
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: ResponsiveScaffold(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Reset Password 🔐',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: isDarkMode ? Colors.white : Colors.black,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),

                            AppFormField(
                              label: 'Email Address',
                              controller: emailController,
                              icon: Icons.email,
                              isDark: isDarkMode,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your email';
                                }
                                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}')
                                    .hasMatch(value)) {
                                  return 'Enter a valid email';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),

                            isLoading
                                ? const Center(child: CircularProgressIndicator())
                                : ElevatedButton.icon(
                              onPressed: () {
                                if (_formKey.currentState!.validate()) {
                                  notifier.sendResetLink(emailController.text.trim());
                                }
                              },
                              icon: const Icon(Icons.send),
                              label: const Text('Send Reset Link'),
                              style: AppButtonStyles.primary(
                                accentColor,
                                isDark: isDarkMode,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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
