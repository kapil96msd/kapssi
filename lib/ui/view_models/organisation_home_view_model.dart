// organisation_home_view_model.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/organisation_home_state.dart';
import '../../data/repositories/auth_repository.dart';
import '../../providers/auth_provider.dart';

final organisationHomeViewModelProvider = StateNotifierProvider.autoDispose<
    OrganisationHomeViewModel, OrganisationHomeState>((ref) {
  final authRepo = ref.read(authRepositoryProvider);
  return OrganisationHomeViewModel(authRepo);
});

class OrganisationHomeViewModel extends StateNotifier<OrganisationHomeState> {
  final AuthRepository _authRepository;

  OrganisationHomeViewModel(this._authRepository)
      : super(OrganisationHomeState());

  Future<void> logout() async {
    state = state.copyWith(isLoggingOut: true, snackbarMessage: null);
    try {
      await _authRepository.logout();
      state = state.copyWith(
        isLoggingOut: false,
        navigateToLogin: true,
        snackbarMessage: "👋 Logged out successfully.",
      );
    } catch (e) {
      state = state.copyWith(
        isLoggingOut: false,
        snackbarMessage: "❌ Logout failed: $e",
      );
    }
  }

  void clearSnackbar() {
    state = state.copyWith(snackbarMessage: null);
  }

  void clearNavigationFlag() {
    state = state.copyWith(navigateToLogin: false);
  }
}
