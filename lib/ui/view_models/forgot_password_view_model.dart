import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../providers/auth_provider.dart';

class ResetPasswordState {
  final bool isLoading;
  final String? snackbarMessage;

  const ResetPasswordState({
    this.isLoading = false,
    this.snackbarMessage,
  });

  ResetPasswordState copyWith({
    bool? isLoading,
    String? snackbarMessage,
  }) {
    return ResetPasswordState(
      isLoading: isLoading ?? this.isLoading,
      snackbarMessage: snackbarMessage,
    );
  }
}

class ResetPasswordViewModel extends StateNotifier<ResetPasswordState> {
  final AuthRepository _authRepository;

  ResetPasswordViewModel(this._authRepository) : super(const ResetPasswordState()); // false = not loading

  Future<void> sendResetLink(String email) async {
    state = state.copyWith(isLoading: true, snackbarMessage: null);

    try {
      await _authRepository.sendPasswordResetEmail(email);
      state = state.copyWith(snackbarMessage: "✅ Password reset email sent");
    } catch (e) {
      state = state.copyWith(snackbarMessage: "❌ Failed to send reset email: $e");
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void clearSnackbar() {
    state = state.copyWith(snackbarMessage: null);
  }
}

final resetPasswordViewModelProvider = StateNotifierProvider.autoDispose<
    ResetPasswordViewModel, ResetPasswordState>((ref) {
  final repo = ref.read(authRepositoryProvider);
  return ResetPasswordViewModel(repo);
});
