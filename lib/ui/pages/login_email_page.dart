import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../theme/app_spacing.dart';
import '../../../theme/app_colors.dart';
import '../../../providers/theme_provider.dart';
import '../view_models/login_email_view_model.dart';
import '../widgets/action_button.dart';
import '../widgets/form/app_form_field.dart';
import '../widgets/responsive_scaffold.dart'; // ✅ Add this

class LoginEmailScreen extends ConsumerStatefulWidget {
  const LoginEmailScreen({super.key});

  @override
  ConsumerState<LoginEmailScreen> createState() => _LoginEmailScreenState();
}

class _LoginEmailScreenState extends ConsumerState<LoginEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeViewModelProvider);
    final isDarkMode = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);
    final accentColor = isDarkMode ? AppColors.darkAccent : AppColors.accent;

    final state = ref.watch(loginViewModelProvider);
    final notifier = ref.read(loginViewModelProvider.notifier);

    ref.listen(loginViewModelProvider, (previous, next) {
      if (next.snackbarMessage != null && next.snackbarMessage != previous?.snackbarMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.snackbarMessage!)),
        );
        notifier.clearSnackbar(); // 👈 Clear it to avoid showing again
      }
      if (next.navigateTo != null && next.navigateTo != previous?.navigateTo) {
        context.go(next.navigateTo!);
        notifier.clearNavigation();
      }
    });

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black : Colors.white,
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.horizontalMd.copyWith(top: 16, bottom: 16),
          child: Column(
            children: [
              // 🔝 Top bar: Logo & Theme Toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => context.pushReplacement('/login'),
                    child: SizedBox(
                      height: 40,
                      child: Image.asset(
                        'assets/logo/logo.png',
                        errorBuilder: (_, __, ___) =>
                        const Text('Logo', style: TextStyle(fontSize: 20)),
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

              // 📱 Responsive form section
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
                              'Welcome Back 👋',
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
                              onChanged: (_) => notifier.clearError(),
                              isDark: isDarkMode,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Email cannot be empty';
                                }
                                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}')
                                    .hasMatch(value)) {
                                  return 'Enter a valid email';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),

                            AppFormField(
                              label: 'Password',
                              controller: passwordController,
                              obscureText: true,
                              icon: Icons.lock,
                              onChanged: (_) => notifier.clearError(),
                              isDark: isDarkMode,
                              validator: (value) {
                                if (value == null || value.length < 6) {
                                  return 'Password must be at least 6 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),

                            Align(
                              alignment: Alignment.center,
                              child: TextButton(
                                onPressed: () {
                                  context.push('/reset-password',
                                      extra: emailController.text.trim());
                                },
                                child: Text('Forgot password?',
                                    style: TextStyle(color: accentColor)),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),

                            ActionButton(
                              onPressed: () {
                                if (state.isLoading) return;

                                if (_formKey.currentState!.validate()) {
                                  notifier.login(
                                    email: emailController.text.trim(),
                                    password: passwordController.text.trim(),
                                    context: context,
                                  );
                                }
                              },
                              isDarkMode: isDarkMode,
                              isLoading: state.isLoading,
                              accentColor: accentColor,
                              label: 'Login',
                              icon: Icons.login,
                            ),
                            const SizedBox(height: AppSpacing.xl),

                            Column(
                              children: [
                                const Text(
                                  "Don't have an account?",
                                  style: TextStyle(color: Colors.grey),
                                ),
                                TextButton(
                                  onPressed: () => context.go('/signup'),
                                  child: Text("Create Account",
                                      style: TextStyle(color: accentColor)),
                                ),
                              ],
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