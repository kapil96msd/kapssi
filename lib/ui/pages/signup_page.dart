import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../providers/theme_provider.dart';
import '../view_models/signup_view_model.dart';
import '../widgets/action_button.dart';
import '../widgets/form/app_form_field.dart';
import '../widgets/responsive_scaffold.dart'; // ✅ import the wrapper

class SignupPage extends ConsumerStatefulWidget {
  const SignupPage({super.key});

  @override
  ConsumerState<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends ConsumerState<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeViewModelProvider);
    final isDarkMode = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);
    final accentColor = isDarkMode ? AppColors.darkAccent : AppColors.accent;

    final state = ref.watch(signupViewModelProvider);
    final notifier = ref.read(signupViewModelProvider.notifier);

    ref.listen(signupViewModelProvider, (previous, next) {
      if (next.error != null && next.error != previous?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!)),
        );
        notifier.clearError();
      }

      if (next.snackbarMessage != null && next.snackbarMessage != previous?.snackbarMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.snackbarMessage!)),
        );
        notifier.clearSnackbar();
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
              // 🔝 Top bar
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
                    onPressed: () => ref.read(themeViewModelProvider.notifier).toggleTheme(),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),

              // 📱 Form section wrapped in ResponsiveScaffold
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
                              'Create an Account 👤',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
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
                              onChanged: (_) => notifier.clearError(),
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
                              isDark: isDarkMode,
                              onChanged: (_) => notifier.clearError(),
                              validator: (value) {
                                if (value == null || value.length < 6) {
                                  return 'Password must be at least 6 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),

                            AppFormField(
                              label: 'Confirm Password',
                              controller: confirmPasswordController,
                              obscureText: true,
                              icon: Icons.lock_outline,
                              isDark: isDarkMode,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Confirm Password cannot be empty';
                                }
                                if (value != passwordController.text) {
                                  return 'Passwords do not match';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),

                            ActionButton(
                              onPressed: () {
                                if (state.isLoading) return;

                                if (_formKey.currentState!.validate()) {
                                  notifier.signup(
                                    email: emailController.text.trim(),
                                    password: passwordController.text.trim(),
                                    context: context,
                                  );
                                }
                              },
                              isDarkMode: isDarkMode,
                              isLoading: state.isLoading,
                              accentColor: accentColor,
                              label: 'Sign Up',
                              icon: Icons.person_add,
                            ),

                            const SizedBox(height: AppSpacing.xl),

                            Column(
                              children: [
                                const Text(
                                  "Already have an account?",
                                  style: TextStyle(color: Colors.grey),
                                ),
                                TextButton(
                                  onPressed: () => context.go('/login'),
                                  child: Text("Login", style: TextStyle(color: accentColor)),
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
