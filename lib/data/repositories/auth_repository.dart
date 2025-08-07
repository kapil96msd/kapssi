// lib/data/repositories/auth_repository.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_auth_service.dart';

class AuthRepository {
  final FirebaseAuthService _authService;

  AuthRepository(this._authService);

  /// 🔐 Login User and check for email verification
  Future<User?> loginUser(String email, String password) {
    return _authService.signIn(email, password);
  }

  /// 🔓 Logout user
  Future<void> logout() => _authService.signOut();

  /// 👤 Get current logged in user
  User? getCurrentUser() => _authService.currentUser;

  /// 📩 Send Reset Password Email
  Future<void> sendPasswordResetEmail(String email) =>
      _authService.sendPasswordResetEmail(email);

  /// 🚀 Signup for Organisation role
  Future<User?> signUpAsOrganisation(String email, String password) {
    return _authService.signUp(
      email: email,
      password: password,
      role: 'organisation',
    );
  }

  /// 🔍 Get user role from Firestore
  Future<String?> getUserRole(String uid) async {
    return await _authService.getUserRole(uid);
  }

  /// 💾 Save or update role in Firestore
  Future<void> saveUserRole(String uid, String role) async {
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'role': role,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
