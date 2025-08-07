import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../../../theme/app_colors.dart';
import '../../../providers/theme_provider.dart';
import '../../theme/app_button_styles.dart';
import '../../theme/app_spacing.dart';
import '../view_models/email_verification_view_model.dart';
import '../widgets/responsive_scaffold.dart'; // ✅ new import

class EmailVerificationPage extends ConsumerStatefulWidget {
  const EmailVerificationPage({super.key});

  @override
  ConsumerState<EmailVerificationPage> createState() => _EmailVerificationPageState();
}

class _EmailVerificationPageState extends ConsumerState<EmailVerificationPage> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _startVerificationCheck();
  }

  void _startVerificationCheck() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      final isVerified = await ref.read(emailVerificationViewModelProvider.notifier).checkVerificationStatus();
      if (isVerified && mounted) {
        timer.cancel(); // ✅ use the passed-in Timer instance
        context.go('/login');
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _resendVerificationEmail() async {
    try {
      await ref.read(emailVerificationViewModelProvider.notifier).resendVerificationEmail();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("📩 Verification email sent")),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Failed to resend email: $e")),
      );
    }
  }

  Future<void> _checkManually() async {
    final isVerified = await ref.read(emailVerificationViewModelProvider.notifier).checkVerificationStatus();
    if (!mounted) return;

    if (isVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Email verified! Redirecting...")),
      );
      _timer.cancel();
      context.go('/login');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Email not verified yet")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(emailVerificationViewModelProvider);
    final isLoading = state.isLoading;
    final themeMode = ref.watch(themeViewModelProvider);
    final isDarkMode = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);
    final color = isDarkMode ? AppColors.darkAccent : AppColors.accent;

    ref.listen(emailVerificationViewModelProvider, (previous, next) {
      if (next.snackbarMessage != null &&
          next.snackbarMessage != previous?.snackbarMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.snackbarMessage!)),
        );
        ref.read(emailVerificationViewModelProvider.notifier).clearSnackbar();
      }
    });

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black : Colors.white,
      appBar: AppBar(
        title: const Text('Email Verification'),
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: ResponsiveScaffold(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Please verify your email to continue.',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: isDarkMode ? Colors.white : Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                // 🎞️ Lottie animation
                Lottie.asset(
                  'assets/animations/email_check.json',
                  width: 200,
                  repeat: true,
                ),
                const SizedBox(height: AppSpacing.lg),
                ElevatedButton.icon(
                  onPressed: state.isLoading || !state.canResend ? null : _resendVerificationEmail,
                  label: Text(
                    state.isLoading
                        ? 'Resending...'
                        : state.canResend
                        ? 'Resend Verification Email'
                        : 'Wait ${state.cooldown}s',
                  ),
                  style: AppButtonStyles.primary(color, isDark: isDarkMode),
                ),
                const SizedBox(height: AppSpacing.lg),
                OutlinedButton.icon(
                  onPressed: isLoading ? null : _checkManually,
                  icon: const Icon(Icons.refresh),
                  label: Text(isLoading ? 'Checking...' : 'I have verified'),
                  style: AppButtonStyles.outlined(color), // ✅ using your shared style
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
