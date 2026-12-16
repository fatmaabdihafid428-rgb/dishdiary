import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/user_model.dart';
import 'service_interfaces.dart';

class AuthenticationException implements Exception {
  const AuthenticationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class FirebaseAuthenticationService implements AuthenticationService {
  FirebaseAuthenticationService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  String? get currentUid => _auth.currentUser?.uid;

  @override
  Stream<UserModel?> get userChanges => _auth.authStateChanges().asyncMap(
    (user) => user == null ? null : _loadProfile(user),
  );

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthenticationException(
          'Account creation did not return a user. Please try again.',
        );
      }
      await user.updateDisplayName(name.trim());
      await _writeNewProfile(user, name.trim());
      return await _loadProfile(user);
    } on FirebaseAuthException catch (error) {
      throw AuthenticationException(_authMessage(error));
    }
  }

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthenticationException(
          'Sign-in did not return a user. Please try again.',
        );
      }
      return await _loadProfile(user);
    } on FirebaseAuthException catch (error) {
      throw AuthenticationException(_authMessage(error));
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      throw AuthenticationException(_authMessage(error));
    }
  }

  @override
  Future<UserModel> updateProfile(UserModel profile) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthenticationException('Sign in to edit your profile.');
    }

    try {
      if (profile.email.trim().toLowerCase() !=
          (user.email ?? '').toLowerCase()) {
        await user.verifyBeforeUpdateEmail(profile.email.trim());
      }
      await user.updateDisplayName(profile.name.trim());
      await _firestore.collection('users').doc(user.uid).set({
        'name': profile.name.trim(),
        'bio': profile.bio.trim(),
      }, SetOptions(merge: true));
      final claims = await user.getIdTokenResult();
      return profile.copyWith(
        uid: user.uid,
        email: user.email ?? profile.email,
        role: claims.claims?['admin'] == true ? 'admin' : 'user',
      );
    } on FirebaseAuthException catch (error) {
      throw AuthenticationException(_authMessage(error));
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  Future<UserModel> _loadProfile(User user) async {
    final reference = _firestore.collection('users').doc(user.uid);
    final snapshot = await reference.get();
    if (!snapshot.exists) {
      await _writeNewProfile(
        user,
        user.displayName ?? _nameFromEmail(user.email),
      );
      return _loadProfile(user);
    }

    final data = snapshot.data()!;
    final token = await user.getIdTokenResult();
    final role = token.claims?['admin'] == true ? 'admin' : 'user';
    final email = user.email ?? '';
    if (data['email'] != email) {
      await reference.set({'email': email}, SetOptions(merge: true));
    }
    return UserModel(
      uid: user.uid,
      name: data['name'] as String? ?? user.displayName ?? 'DishDiary Cook',
      email: email,
      role: role,
      bio:
          data['bio'] as String? ??
          'Home cook, food lover, and recipe collector.',
    );
  }

  Future<void> _writeNewProfile(User user, String name) {
    return _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': name,
      'email': user.email,
      'role': 'user',
      'bio': 'Home cook, food lover, and recipe collector.',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  String _nameFromEmail(String? email) {
    final prefix = email?.split('@').first.trim();
    if (prefix == null || prefix.isEmpty) return 'DishDiary Cook';
    return prefix[0].toUpperCase() + prefix.substring(1);
  }

  String _authMessage(FirebaseAuthException error) {
    return switch (error.code) {
      'email-already-in-use' => 'An account already exists for that email.',
      'invalid-email' => 'Enter a valid email address.',
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => 'Email or password is incorrect.',
      'weak-password' =>
        'Choose a stronger password with at least 6 characters.',
      'user-disabled' => 'This account has been disabled.',
      'too-many-requests' => 'Too many attempts. Please wait and try again.',
      'operation-not-allowed' =>
        'Email/password sign-in is not enabled in Firebase Authentication.',
      'requires-recent-login' =>
        'Please sign in again before changing your email.',
      'network-request-failed' =>
        'Network error. Check your connection and try again.',
      _ => error.message ?? 'Authentication failed. Please try again.',
    };
  }
}
