import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  // Use FirebaseAuth.instance lazily to avoid accessing Firebase before initialization
  FirebaseAuth get _firebaseAuth => FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  // Anonymous sign-in (used for mock OTP bypass)
  Future<UserCredential> signInAnonymously() async {
    return await _firebaseAuth.signInAnonymously();
  }

  // Phone OTP Login
  Future<String> sendPhoneOTP(String phoneNumber) async {
    // Ensure Firebase is initialized
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase not initialized');
    }

    print('AuthService.sendPhoneOTP called with: $phoneNumber');

    final completer = Completer<String>();

    await _firebaseAuth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) async {
        print('onVerificationCompleted: credential=$credential');
        try {
          final userCred = await _firebaseAuth.signInWithCredential(credential);
          print('Signed in automatically: ${userCred.user?.uid}');
        } catch (e, st) {
          print('Error signing in automatically: $e\n$st');
        }
        if (!completer.isCompleted)
          completer.completeError(Exception('Auto-retrieval completed'));
      },
      verificationFailed: (FirebaseAuthException e) async {
        print(
          'onVerificationFailed: code=${e.code}, message=${e.message}, stack=${e.stackTrace}',
        );
        if (!completer.isCompleted) completer.completeError(e);
      },
      codeSent: (String verificationId, int? resendToken) {
        print(
          'onCodeSent: verificationId=$verificationId, resendToken=$resendToken',
        );
        if (!completer.isCompleted) completer.complete(verificationId);
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        print('onCodeAutoRetrievalTimeout: verificationId=$verificationId');
        if (!completer.isCompleted)
          completer.completeError(Exception('Auto retrieval timeout'));
      },
    );

    return completer.future;
  }

  // Verify OTP
  Future<UserCredential> verifyPhoneOTP({
    required String verificationId,
    required String otp,
  }) async {
    try {
      if (Firebase.apps.isEmpty) {
        throw Exception('Firebase not initialized');
      }

      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );
      return await _firebaseAuth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw Exception('OTP verification failed: ${e.message}');
    }
  }

  // Google Sign-In — always shows account picker via signOut() before signIn()
  Future<UserCredential> signInWithGoogle() async {
    final GoogleSignIn googleSignIn = GoogleSignIn(
      scopes: ['email'],
      signInOption: SignInOption.standard,
    );

    try {
      // Sign out of Google first to force account picker (no consent popup)
      await googleSignIn.signOut();

      print('🔵 AuthService: Showing account picker...');
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        print('🔴 AuthService: User cancelled Google sign-in');
        throw Exception('Google sign-in cancelled');
      }

      print('🟢 AuthService: User selected: ${googleUser.email}');

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final result = await _firebaseAuth.signInWithCredential(credential);
      print('🟢 AuthService: Firebase login successful: ${result.user?.uid}');
      return result;
    } on FirebaseAuthException catch (e) {
      print('🔴 AuthService: FirebaseAuthException - ${e.code}: ${e.message}');
      throw Exception('Google sign-in failed: ${e.message}');
    } catch (e) {
      print('🔴 AuthService: Error - $e');
      throw Exception('Google sign-in failed: $e');
    }
  }

  // Sign Out — clears both Firebase and Google sessions
  Future<void> signOut() async {
    final GoogleSignIn googleSignIn = GoogleSignIn();
    await Future.wait([_firebaseAuth.signOut(), googleSignIn.signOut()]);
  }

  // Get ID Token
  Future<String?> getIdToken() async {
    return await _firebaseAuth.currentUser?.getIdToken();
  }

  // Update User Profile
  Future<void> updateUserProfile({
    String? displayName,
    String? photoUrl,
  }) async {
    await _firebaseAuth.currentUser?.updateProfile(
      displayName: displayName,
      photoURL: photoUrl,
    );
  }
}
