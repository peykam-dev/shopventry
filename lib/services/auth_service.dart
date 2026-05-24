import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:the_apple_sign_in/the_apple_sign_in.dart' as apple;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // v7.x provides initialize() and requires serverClientId
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  // Client ID from user's snippet
  static const String _androidServerClientId =
      '766702271633-79h3knql0db44koegmvp7o1p6m0l0lci.apps.googleusercontent.com';

  late final Future<void> _googleInit = _googleSignIn
      .initialize(serverClientId: _androidServerClientId)
      .then((_) {});

  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(PhoneAuthCredential) verificationCompleted,
    required Function(FirebaseAuthException) verificationFailed,
    required Function(String, int?) codeSent,
    required Function(String) codeAutoRetrievalTimeout,
  }) async {
    await _firebaseAuth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: verificationCompleted,
      verificationFailed: verificationFailed,
      codeSent: codeSent,
      codeAutoRetrievalTimeout: codeAutoRetrievalTimeout,
    );
  }

  Future<UserModel?> signInWithPhoneCredential(
    PhoneAuthCredential credential,
  ) async {
    try {
      final userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );
      final user = userCredential.user;

      if (user != null) {
        return await _createOrUpdateUserInFirestore(user);
      }
      return null;
    } catch (e) {
      debugPrint("Phone Sign-In Error: $e");
      rethrow;
    }
  }

  Future<UserModel?> signInWithGoogle() async {
    try {
      await _googleInit;

      // New method name is 'authenticate' in v7.x
      final GoogleSignInAccount? googleUser = await _googleSignIn
          .authenticate();

      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );
      final user = userCredential.user;

      if (user != null) {
        return await _createOrUpdateUserInFirestore(user);
      }
      return null;
    } catch (e) {
      debugPrint("Google Sign-In Error: $e");
      // Clean up on failure
      await _googleSignIn.signOut();
      await _firebaseAuth.signOut();
      rethrow;
    }
  }

  Future<UserModel?> signInWithApple() async {
    try {
      if (!(await apple.TheAppleSignIn.isAvailable())) {
        debugPrint("Apple Sign-In is not available on this device.");
        return null;
      }

      final result = await apple.TheAppleSignIn.performRequests([
        const apple.AppleIdRequest(
          requestedScopes: [apple.Scope.email, apple.Scope.fullName],
        ),
      ]);

      switch (result.status) {
        case apple.AuthorizationStatus.authorized:
          final appleIdCredential = result.credential!;
          final oAuthProvider = OAuthProvider('apple.com');
          final credential = oAuthProvider.credential(
            idToken: appleIdCredential.identityToken != null
                ? utf8.decode(appleIdCredential.identityToken!)
                : null,
            accessToken: appleIdCredential.authorizationCode != null
                ? utf8.decode(appleIdCredential.authorizationCode!)
                : null,
          );

          final userCredential = await _firebaseAuth.signInWithCredential(
            credential,
          );
          final firebaseUser = userCredential.user!;

          if (appleIdCredential.fullName != null) {
            final fullName = appleIdCredential.fullName!;
            if (fullName.givenName != null && fullName.familyName != null) {
              final displayName =
                  '${fullName.givenName} ${fullName.familyName}';
              await firebaseUser.updateDisplayName(displayName);
            }
          }

          return await _createOrUpdateUserInFirestore(
            firebaseUser,
            isAppleUser: true,
          );

        case apple.AuthorizationStatus.error:
          throw PlatformException(
            code: 'ERROR_AUTHORIZATION_DENIED',
            message: result.error.toString(),
          );

        case apple.AuthorizationStatus.cancelled:
          return null;

        default:
          throw UnimplementedError();
      }
    } catch (e) {
      debugPrint("Apple Sign-In Error: $e");
      rethrow;
    }
  }

  Future<UserModel?> _createOrUpdateUserInFirestore(
    User user, {
    bool isAppleUser = false,
  }) async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final snap = await docRef.get();

    final now = DateTime.now();
    final isoNow = now.toUtc().toIso8601String();

    Map<String, dynamic> data = {};

    // Structure from user snippet
    data['username'] = isAppleUser
        ? "Apple User"
        : (user.displayName ?? 'User');
    data['email'] = user.email ?? '';
    data['photoUrl'] = isAppleUser
        ? 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/fa/Apple_logo_black.svg/1563px-Apple_logo_black.svg.png'
        : (user.photoURL ?? '');

    data['createdAt'] = snap.exists
        ? (snap.get('createdAt') ?? isoNow)
        : isoNow;
    data['updatedAt'] = isoNow;

    // Retain existing shopventry fields
    data['phoneNumber'] = user.phoneNumber ?? '';
    data['hasCompletedOnboarding'] = snap.exists
        ? (snap.get('hasCompletedOnboarding') ?? false)
        : false;

    await docRef.set(data, SetOptions(merge: true));

    return UserModel.fromFirestore(await docRef.get());
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _firebaseAuth.signOut();
  }

  User? getCurrentUser() => _firebaseAuth.currentUser;

  Stream<User?> authStateChanges() => _firebaseAuth.authStateChanges();

  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
    } catch (e) {
      debugPrint('Error getting user data: $e');
      rethrow;
    }
    return null;
  }

  Future<void> updateUserData(UserModel user) async {
    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(user.toFirestore(), SetOptions(merge: true));
  }
}
