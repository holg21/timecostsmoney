import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';
import '../models/app_user.dart';

class AuthService {
  AuthService() {
    debugPrint('AuthService STUB initialized');
  }

  // Local state for admin
  final _localUserSubject = BehaviorSubject<AppUser?>.seeded(null);

  // Stream of auth changes
  Stream<AppUser?> get authStateChanges => _localUserSubject.stream;

  // Get current user
  AppUser? get currentUser => _localUserSubject.value;

  // Local Sign In
  Future<void> signInLocal(String username, String password) async {
    // Hardcoded credentials for development/bypass
    debugPrint('Attempting local sign in: $username');
    if (username == 'admin' && password == 'admin') {
      final adminUser = AppUser(
        id: 'local_admin_id',
        email: 'admin@local.test',
        displayName: 'Local Admin',
        creationTime: DateTime.now(),
      );
      _localUserSubject.add(adminUser);
      debugPrint('Local sign in successful');
    } else {
      throw Exception('Invalid username or password');
    }
  }

  // Sign in with Google (STUB)
  Future<void> signInWithGoogle() async {
    debugPrint('Google Sign In is currently disabled in STUB mode.');
    throw Exception('Google Sign In Disabled for Debugging');
  }

  // Sign out
  Future<void> signOut() async {
    _localUserSubject.add(null);
  }

  // Update Display Name
  Future<void> updateDisplayName(String newName) async {
    final currentUser = _localUserSubject.value;
    if (currentUser == null) return;

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    final updatedUser = AppUser(
      id: currentUser.id,
      email: currentUser.email,
      displayName: newName,
      photoUrl: currentUser.photoUrl,
      creationTime: currentUser.creationTime,
    );
    _localUserSubject.add(updatedUser);
  }

  // Update Photo URL
  Future<void> updatePhotoUrl(String newPhotoUrl) async {
    final currentUser = _localUserSubject.value;
    if (currentUser == null) return;

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    final updatedUser = AppUser(
      id: currentUser.id,
      email: currentUser.email,
      displayName: currentUser.displayName,
      photoUrl: newPhotoUrl,
      creationTime: currentUser.creationTime,
    );
    _localUserSubject.add(updatedUser);
  }

  // Change Password (Mock)
  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // In a real app, we would verify currentPassword with the backend
    if (currentPassword != 'admin') {
      // Mock check
      throw Exception('Incorrect current password');
    }

    // In a real app, we would send newPassword to backend
    debugPrint('Password changed to: $newPassword');
  }

  // Mock Database for users: 'email' -> AppUser
  final Map<String, AppUser> _mockUserDb = {};

  // Mock Verification Codes: 'email' -> 'code'
  final Map<String, String> _verificationCodes = {};

  // Mock Pending Users data (password is not stored for simplicity in this mock)
  final Map<String, Map<String, String>> _pendingSignups = {};

  // Sign Up Flow - Step 1: Request Verification
  Future<void> signUp(String name, String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 1000));

    if (_mockUserDb.containsKey(email)) {
      throw Exception('Email already in use.');
    }

    // Generate 6 digit code
    final code =
        (100000 + DateTime.now().millisecondsSinceEpoch % 900000).toString();
    _verificationCodes[email] = code;
    _pendingSignups[email] = {
      'name': name,
      'email': email,
      'password': password, // In real app, hash this!
    };

    // "Send" Email
    debugPrint('--------------------------------------------------');
    debugPrint('EMAIL SERVICE IMPLEMENTATION (MOCK)');
    debugPrint('To: $email');
    debugPrint('Subject: Verify your account');
    debugPrint('Body: Your verification code is: $code');
    debugPrint('--------------------------------------------------');
  }

  // Sign Up Flow - Step 2: Verify Code
  Future<void> verifyEmail(String email, String code) async {
    await Future.delayed(const Duration(milliseconds: 1000));

    final storedCode = _verificationCodes[email];
    if (storedCode == null || storedCode != code) {
      throw Exception('Invalid verification code.');
    }

    final userData = _pendingSignups[email];
    if (userData == null) {
      throw Exception('Session expired. Please sign up again.');
    }

    // Create User
    final newUser = AppUser(
      id: DateTime.now().toIso8601String(), // Random ID
      email: userData['email'],
      displayName: userData['name'],
      creationTime: DateTime.now(),
    );

    // Save to "DB"
    _mockUserDb[email] = newUser;

    // Clean up
    _verificationCodes.remove(email);
    _pendingSignups.remove(email);

    // Login immediately
    _localUserSubject.add(newUser);
  }
}
