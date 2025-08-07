import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../ui/pages/email_verification_page.dart';
import '../ui/pages/forgot_password_page.dart';
import '../ui/pages/login_page.dart';
import '../ui/pages/login_email_page.dart';
import '../ui/pages/organisation_home_page.dart';
import '../ui/pages/organisation_info_page.dart';
import '../ui/pages/signup_page.dart';

final GoRouter appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/login-email',
      builder: (context, state) => const LoginEmailScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupPage(),
    ),
    GoRoute(
      path: '/reset-password',
      builder: (context, state) {
        final email = state.extra as String?;
        return ResetPasswordPage(prefilledEmail: email);
      },
    ),
    GoRoute(
      path: '/verify-email',
      builder: (context, state) => const EmailVerificationPage(),
    ),
    GoRoute(
      path: '/organisation-home',
      builder: (context, state) => const OrganisationHomePage(),
    ),
    GoRoute(
      path: '/organisation-info',
      builder: (context, state) {
        final orgId = state.extra;
        if (orgId is! String) {
          return const Scaffold(
            body: Center(child: Text("❌ Missing organisation ID")),
          );
        }
        return OrganisationInfoPage(organisationId: orgId);
      },
    ),
  ],
);
