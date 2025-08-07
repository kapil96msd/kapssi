// organisation_home_state.dart
class OrganisationHomeState {
  final bool isLoggingOut;
  final String? snackbarMessage;
  final bool navigateToLogin;

  OrganisationHomeState({
    this.isLoggingOut = false,
    this.snackbarMessage,
    this.navigateToLogin = false,
  });

  OrganisationHomeState copyWith({
    bool? isLoggingOut,
    String? snackbarMessage,
    bool? navigateToLogin,
  }) {
    return OrganisationHomeState(
      isLoggingOut: isLoggingOut ?? this.isLoggingOut,
      snackbarMessage: snackbarMessage,
      navigateToLogin: navigateToLogin ?? this.navigateToLogin,
    );
  }
}
