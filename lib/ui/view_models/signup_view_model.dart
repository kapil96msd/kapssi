// lib/ui/view_models/signup_view_model.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../providers/auth_provider.dart';

class SignupState {
  final bool isLoading;
  final String? error;
  final bool signupSuccess;
  final String? snackbarMessage;
  final String? navigateTo;

  const SignupState({
    this.isLoading = false,
    this.error,
    this.signupSuccess = false,
    this.snackbarMessage,
    this.navigateTo,
  });

  SignupState copyWith({
    bool? isLoading,
    String? error,
    bool? signupSuccess,
    String? snackbarMessage,
    String? navigateTo,
  }) {
    return SignupState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      signupSuccess: signupSuccess ?? this.signupSuccess,
      snackbarMessage: snackbarMessage ?? this.snackbarMessage,
      navigateTo: navigateTo ?? this.navigateTo,
    );
  }
}

class SignupViewModel extends StateNotifier<SignupState> {
  final AuthRepository _authRepository;

  SignupViewModel(this._authRepository) : super(const SignupState());

  Future<void> signup({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    state = state.copyWith(isLoading: true, error: null, signupSuccess: false);

    try {
      final user = await _authRepository.signUpAsOrganisation(email, password);

      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      }

      // ✅ Instead of showing snackbar here, update state to indicate success
      state = state.copyWith(
        signupSuccess: true,
        snackbarMessage: 'Signup successful. Please verify your email.',
        navigateTo: '/verify-email',
      );


    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException: ${e.code} - ${e.message}');
      state = state.copyWith(error: e.message);
    } catch (e, stackTrace) {
      debugPrint('Unexpected error during signup: $e');
      debugPrintStack(stackTrace: stackTrace);
      state = state.copyWith(error: 'Unexpected error occurred');
    } finally {
      if (context.mounted) {
        state = state.copyWith(isLoading: false);
      }
    }
  }

  void clearError() => state = state.copyWith(error: null);
  void clearSnackbar() => state = state.copyWith(snackbarMessage: null);
  void clearNavigation() => state = state.copyWith(navigateTo: null);
}

final signupViewModelProvider = StateNotifierProvider.autoDispose<SignupViewModel, SignupState>((ref) {
  final authRepo = ref.read(authRepositoryProvider);
  return SignupViewModel(authRepo);
});