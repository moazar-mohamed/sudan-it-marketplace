import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

import '../../domain/exceptions/auth_exception.dart';
import '../models/auth_user_model.dart';
import 'auth_remote_data_source.dart';
import '../../../../core/logging/debug_log.dart';

/// The auth error code for a failed Google sign-in.
///
/// Android reports status 16 for two different things and only the text tells
/// them apart: "Cancelled by user." (the account picker was closed: a quiet
/// cancel) and "Account reauth failed." (the account on the device must sign in
/// again). Treating the second as a cancel made the button look broken, so it
/// gets its own code and the user is told what to do.
String googleSignInFailureCode(GoogleSignInException error) {
  final description = (error.description ?? '').toLowerCase();
  switch (error.code) {
    case GoogleSignInExceptionCode.canceled:
      return description.contains('reauth')
          ? 'google-reauth-required'
          : 'canceled';
    case GoogleSignInExceptionCode.clientConfigurationError:
    case GoogleSignInExceptionCode.providerConfigurationError:
      return 'google-config-error';
    default:
      return 'google-sign-in-failed';
  }
}

/// Runs a Google sign-in [attempt], and once more when Android answers
/// "[16] Account reauth failed.": it says that while it refreshes the
/// device's Google account, and asking again moments later succeeds (seen on
/// a Pixel emulator, 2026-09-29). Only a second failure reaches the user.
Future<T> retryGoogleReauthOnce<T>(
  Future<T> Function() attempt, {
  Duration pause = const Duration(milliseconds: 800),
}) async {
  try {
    return await attempt();
  } on GoogleSignInException catch (error) {
    if (googleSignInFailureCode(error) != 'google-reauth-required') rethrow;
    debugLog('FirebaseAuthDS', 'Google asked to sign in again; retrying once');
    await Future<void>.delayed(pause);
    return attempt();
  }
}

class FirebaseAuthRemoteDataSource implements AuthRemoteDataSource {
  FirebaseAuthRemoteDataSource({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;

  // The Android/iOS OAuth redirect flow behind FirebaseAuth's
  // signInWithProvider(GoogleAuthProvider()) opens a full system browser tab
  // to https://<project>.firebaseapp.com/__/auth/handler, which fails there
  // with "missing initial state" once Chrome partitions storage between that
  // tab and the one that set the pre-redirect state. The native google_sign_in
  // SDK avoids the browser redirect entirely, so it is used here instead.
  static const _googleServerClientId =
      '442723121540-goimshsfq84ig1knd2ikl1hs46pupjrr.apps.googleusercontent.com';
  static bool _googleSignInInitialized = false;

  Future<GoogleSignIn> _googleSignIn() async {
    final instance = GoogleSignIn.instance;
    if (!_googleSignInInitialized) {
      await instance.initialize(serverClientId: _googleServerClientId);
      _googleSignInInitialized = true;
    }
    return instance;
  }

  @override
  Stream<AuthUserModel?> authStateChanges() {
    return _firebaseAuth.authStateChanges().map(_mapUser);
  }

  @override
  AuthUserModel? get currentUser => _mapUser(_firebaseAuth.currentUser);

  @override
  Future<AuthUserModel> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _run(() async {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _requireUser(credential.user);
    });
  }

  @override
  Future<AuthUserModel> signUpWithEmail({
    required String email,
    required String password,
  }) {
    return _run(() async {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = _requireUser(credential.user);
      try {
        await credential.user?.sendEmailVerification();
      } on FirebaseAuthException catch (error) {
        // The account exists either way; the verification screen offers a
        // "Resend" action, so a failed send here must not fail sign-up.
        debugLog('FirebaseAuthDS', 'sendEmailVerification on sign-up failed: '
            '${error.code} ${error.message}');
      }
      return user;
    });
  }

  @override
  Future<({AuthUserModel user, bool isNewUser, String? displayName})>
      signInWithGoogle() {
    return _run(() async {
      if (kIsWeb) {
        // google_sign_in has no authenticate() on web; the Firebase JS SDK
        // popup flow works there without an extra client id.
        final credential = await _firebaseAuth.signInWithPopup(
          GoogleAuthProvider(),
        );
        final user = _requireUser(credential.user);
        return (
          user: user,
          isNewUser: credential.additionalUserInfo?.isNewUser ?? false,
          displayName: credential.user?.displayName,
        );
      }
      final googleSignIn = await _googleSignIn();
      final googleAccount =
          await retryGoogleReauthOnce(googleSignIn.authenticate);
      final idToken = googleAccount.authentication.idToken;
      if (idToken == null) {
        throw const AuthException(
          'Google sign-in did not return an identity token. Please try again.',
          code: 'google-id-token-missing',
        );
      }
      final credential = await _firebaseAuth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
      final user = _requireUser(credential.user);
      return (
        user: user,
        isNewUser: credential.additionalUserInfo?.isNewUser ?? false,
        displayName: credential.user?.displayName,
      );
    });
  }

  /// The Google account is asked for again, to prove who is there before a
  /// step that cannot be taken back.
  Future<void> reauthenticateWithGoogle(User user) {
    return _run(() async {
      if (kIsWeb) {
        await user.reauthenticateWithPopup(GoogleAuthProvider());
        return;
      }
      final googleSignIn = await _googleSignIn();
      final account = await retryGoogleReauthOnce(googleSignIn.authenticate);
      await user.reauthenticateWithCredential(
        GoogleAuthProvider.credential(
          idToken: account.authentication.idToken,
        ),
      );
    });
  }

  @override
  Future<void> signOut() {
    return _run(() async {
      await _firebaseAuth.signOut();
      if (_googleSignInInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    });
  }

  @override
  Future<void> deleteCurrentUser() {
    return _run(() async {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return;
      }
      await user.delete();
    });
  }

  @override
  Future<void> sendEmailVerification() {
    return _run(() async {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw const AuthException(
          'You are not signed in. Please sign in and try again.',
          code: 'no-current-user',
        );
      }
      await user.sendEmailVerification();
    });
  }

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
    String? languageCode,
  }) {
    return _run(() async {
      if (languageCode != null) {
        // Firebase localizes its email template by this code.
        await _firebaseAuth.setLanguageCode(languageCode);
      }
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    });
  }

  /// Reloads the signed-in user, so a freshly verified e-mail shows. When it
  /// is verified, a new ID token is fetched too: the token the app holds was
  /// issued before the verification and still says `email_verified: false`
  /// for up to an hour, and the security rules (placing an order) read the
  /// token, not the reloaded user.
  @override
  Future<AuthUserModel?> reloadCurrentUser() {
    return _run(() async {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return null;
      }
      await user.reload();
      final reloaded = _firebaseAuth.currentUser;
      if (reloaded != null && reloaded.emailVerified) {
        await reloaded.getIdToken(true);
      }
      return _mapUser(reloaded);
    });
  }

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AuthException {
      rethrow;
    } on FirebaseAuthException catch (error) {
      debugLog('FirebaseAuthDS', 'FirebaseAuthException code=${error.code} message=${error.message}');
      throw AuthException(_messageForCode(error.code), code: error.code);
    } on GoogleSignInException catch (error) {
      debugLog('FirebaseAuthDS', 'GoogleSignInException code=${error.code} description=${error.description}');
      final code = googleSignInFailureCode(error);
      throw AuthException(_messageForCode(code), code: code);
    } catch (error, st) {
      debugLog('FirebaseAuthDS', 'Unknown error type=${error.runtimeType} error=$error\n$st');
      throw const AuthException(
        'Authentication failed. Please try again.',
        code: 'unknown',
      );
    }
  }

  AuthUserModel _requireUser(User? user) {
    final mapped = _mapUser(user);
    if (mapped == null) {
      throw const AuthException(
        'Authentication succeeded but no user was returned.',
        code: 'user-missing',
      );
    }
    return mapped;
  }

  AuthUserModel? _mapUser(User? user) {
    if (user == null) {
      return null;
    }
    return AuthUserModel.fromFirebaseUser(user);
  }

  String _messageForCode(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'weak-password':
        return 'Choose a stronger password.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait and try again.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      case 'operation-not-allowed':
        return 'Email and password sign-in is not enabled.';
      case 'canceled':
      case 'popup-closed-by-user':
      case 'web-context-canceled':
        return 'Sign-in was cancelled.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method for this email.';
      case 'google-sign-in-failed':
        return 'Google sign-in failed. Please try again.';
      case 'popup-blocked':
        return 'The browser blocked the Google sign-in pop-up.';
      case 'unauthorized-domain':
        return 'Google sign-in is not authorized for this domain.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
