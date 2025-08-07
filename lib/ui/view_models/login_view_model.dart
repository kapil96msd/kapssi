import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../pages/login_email_page.dart';

final loginViewModelProvider = Provider<LoginViewModel>((ref) {
  return LoginViewModel(ref);
});

class LoginViewModel {
  final Ref ref;

  LoginViewModel(this.ref);

  void goToLoginEmail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginEmailScreen()),
    );
  }

  void goToSignUp(BuildContext context) {
    context.go('/signup');
  }
}
