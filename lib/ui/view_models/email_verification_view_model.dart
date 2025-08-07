  import 'dart:async';
  import 'package:flutter_riverpod/flutter_riverpod.dart';
  import 'package:firebase_auth/firebase_auth.dart';

  class EmailVerificationState {
    final bool isLoading;
    final bool canResend;
    final int cooldown;
    final String? snackbarMessage;

    const EmailVerificationState({
      this.isLoading = false,
      this.canResend = true,
      this.cooldown = 30,
      this.snackbarMessage,
    });

    EmailVerificationState copyWith({
      bool? isLoading,
      bool? canResend,
      int? cooldown,
      String? snackbarMessage,
    }) {
      return EmailVerificationState(
        isLoading: isLoading ?? this.isLoading,
        canResend: canResend ?? this.canResend,
        cooldown: cooldown ?? this.cooldown,
        snackbarMessage: snackbarMessage,
      );
    }
  }

  class EmailVerificationViewModel extends StateNotifier<EmailVerificationState> {
    EmailVerificationViewModel() : super(const EmailVerificationState());

    final FirebaseAuth _auth = FirebaseAuth.instance;
    Timer? _cooldownTimer;

    Future<void> resendVerificationEmail() async {
      final user = _auth.currentUser;
      if (!state.canResend || user == null || user.emailVerified) return;

      state = state.copyWith(isLoading: true, snackbarMessage: null);
      try {
        await user.sendEmailVerification();
        _startCooldown();
        state = state.copyWith(snackbarMessage: "📩 Verification email sent");
      } catch (e) {
        state = state.copyWith(snackbarMessage: "❌ Failed to resend email: $e");
      } finally {
        state = state.copyWith(isLoading: false);
      }
    }

    Future<bool> checkVerificationStatus() async {
      final user = _auth.currentUser;
      if (user != null) {
        await user.reload();
        return user.emailVerified;
      }
      return false;
    }

    void _startCooldown() {
      _cooldownTimer?.cancel();

      int cooldown = 30;
      state = state.copyWith(canResend: false, cooldown: cooldown);

      _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        cooldown--;
        if (cooldown <= 0) {
          timer.cancel();
          state = state.copyWith(canResend: true, cooldown: 30);
        } else {
          state = state.copyWith(cooldown: cooldown);
        }
      });
    }

    void clearSnackbar() => state = state.copyWith(snackbarMessage: null);

    @override
    void dispose() {
      _cooldownTimer?.cancel();
      super.dispose();
    }
  }

  final emailVerificationViewModelProvider = StateNotifierProvider.autoDispose<
      EmailVerificationViewModel, EmailVerificationState>((ref) {
    return EmailVerificationViewModel();
  });
