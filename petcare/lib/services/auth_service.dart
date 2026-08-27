import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:cloud_firestore/cloud_firestore.dart';

import 'messaging_service.dart';

/// User roles in the PawfectCare app.
enum UserRole {
  petOwner('Pet Owner'),
  petStore('Pet Store Owner'),
  petShelter('Pet Shelter'),
  veterinarian('Veterinarian');

  final String label;
  const UserRole(this.label);

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (r) => r.name == value,
      orElse: () => UserRole.petOwner,
    );
  }
}

/// Wraps Firebase Auth and Firestore user profile creation.
class AuthService extends ChangeNotifier {
  AuthService({fb_auth.FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? fb_auth.FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final fb_auth.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  fb_auth.User? get currentUser => _auth.currentUser;
  Stream<fb_auth.User?> get authStateChanges => _auth.authStateChanges();

  /// Whether the current user's email is verified.
  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  /// Send a verification email to the current user.
  Future<String?> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
      return null; // success
    } on fb_auth.FirebaseAuthException catch (e) {
      return _friendlyError(e);
    } catch (e) {
      return e.toString();
    }
  }

  /// Reload the current user to refresh email verification status.
  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
    notifyListeners();
  }

  /// Sign up with email + password, then store profile in Firestore.
  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
    required String phone,
    required UserRole role,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;

      // Save user profile to Firestore
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role.name,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await MessagingService.instance.registerCurrentToken();

      // Send verification email
      try {
        await credential.user?.sendEmailVerification();
      } catch (_) {
        // Verification email sending is best-effort
      }

      notifyListeners();
      return null; // success
    } on fb_auth.FirebaseAuthException catch (e) {
      return _friendlyError(e);
    } catch (e) {
      return e.toString();
    }
  }

  /// Sign in with email + password.
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      await MessagingService.instance.registerCurrentToken();
      notifyListeners();
      return null; // success
    } on fb_auth.FirebaseAuthException catch (e) {
      return _friendlyError(e);
    } catch (e) {
      return e.toString();
    }
  }

  /// Sign out.
  Future<void> signOut() async {
    await _auth.signOut();
    notifyListeners();
  }

  Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on fb_auth.FirebaseAuthException catch (e) {
      return _friendlyError(e);
    }
  }

  Future<String?> updateProfile({
    required String name,
    required String phone,
  }) async {
    try {
      final uid = currentUser?.uid;
      if (uid == null) return 'Please sign in again.';
      await _firestore.collection('users').doc(uid).set({
        'name': name.trim(),
        'phone': phone.trim(),
      }, SetOptions(merge: true));
      await currentUser?.updateDisplayName(name.trim());
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> changePassword(String password) async {
    try {
      await currentUser?.updatePassword(password);
      return null;
    } on fb_auth.FirebaseAuthException catch (e) {
      return _friendlyError(e);
    }
  }

  /// Fetch the user's role from Firestore.
  Future<UserRole?> getUserRole() async {
    if (currentUser == null) return null;
    final doc = await _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .get();
    if (!doc.exists) return null;
    final data = doc.data()!;
    return UserRole.fromString(data['role'] as String? ?? 'petOwner');
  }

  /// Get the full user profile map from Firestore.
  Future<Map<String, dynamic>?> getUserProfile() async {
    if (currentUser == null) return null;
    final doc = await _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .get();
    if (!doc.exists) return null;
    return doc.data();
  }

  String _friendlyError(fb_auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password is too weak. Please use at least 6 characters.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'Email/password sign-up is not enabled. Please contact support.';
      case 'invalid-credential':
        return 'Invalid email or password. Please check and try again.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return 'Authentication error: ${e.message ?? e.code}';
    }
  }
}
