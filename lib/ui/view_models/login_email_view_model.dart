import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../providers/auth_provider.dart';

final loginViewModelProvider = StateNotifierProvider.autoDispose<LoginEmailViewModel, LoginEmailState>(
      (ref) => LoginEmailViewModel(ref.read(authRepositoryProvider)),
);

class LoginEmailState {
  final bool isLoading;
  final String? errorMessage;
  final String? snackbarMessage;
  final String? navigateTo;

  const LoginEmailState({
    this.isLoading = false,
    this.errorMessage,
    this.snackbarMessage,
    this.navigateTo,
  });

  LoginEmailState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? snackbarMessage,
    String? navigateTo,
  }) {
    return LoginEmailState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      snackbarMessage: snackbarMessage,
      navigateTo: navigateTo ?? this.navigateTo,
    );
  }
}

class LoginEmailViewModel extends StateNotifier<LoginEmailState> {
  final AuthRepository _authRepository;

  LoginEmailViewModel(this._authRepository) : super(const LoginEmailState());

  Future<void> login({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final user = await _authRepository.loginUser(email, password);

      if (user != null) {
        // Check email verification
        if (!user.emailVerified) {
          state = state.copyWith(navigateTo: '/verify-email');
          return;
        }

        final role = await _authRepository.getUserRole(user.uid);

        if (!context.mounted) return;

        if (role == 'organisation') {
          state = state.copyWith(
            snackbarMessage: "✅ Login Successful",
            navigateTo: '/organisation-home',
          );
        } else if (role == 'admin') {
          state = state.copyWith(
            snackbarMessage: "✅ Login Successful",
            navigateTo: '/admin-home',
          );
        } else {
          state = state.copyWith(
            snackbarMessage: "✅ Login Successful",
            navigateTo: '/user-home',
          );
        }
      } else {
        state = state.copyWith(errorMessage: "Login failed: No user found.");
      }
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(errorMessage: _mapErrorCodeToMessage(e.code));
    } catch (_) {
      state = state.copyWith(errorMessage: "Unexpected error occurred.");
    } finally {
      if (context.mounted) {
        state = state.copyWith(isLoading: false);
      }
    }
  }

  String _mapErrorCodeToMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found for this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'invalid-email':
        return 'Invalid email format.';
      case 'email-not-verified':
        return 'Please verify your email before logging in.';
      default:
        return 'Login failed. Please try again.';
    }
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
  void clearSnackbar() {
    state = state.copyWith(snackbarMessage: null);
  }
  void clearNavigation() {
    state = state.copyWith(navigateTo: null);
  }
}
