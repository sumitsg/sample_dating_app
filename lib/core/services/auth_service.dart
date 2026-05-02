import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // ── Current user stream ──────────────────────────────────────────────────────
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  // ── Email & Password ─────────────────────────────────────────────────────────

  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email, password: password,
    );
    await cred.user?.updateDisplayName(name);
    await _createUserDoc(cred.user!, name: name);
    return cred;
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return _auth.signInWithEmailAndPassword(
      email: email, password: password,
    );
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // ── Google Sign-In ───────────────────────────────────────────────────────────

  Future<UserCredential?> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null; // user cancelled

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final cred = await _auth.signInWithCredential(credential);

    // Create doc only if new user
    if (cred.additionalUserInfo?.isNewUser ?? false) {
      await _createUserDoc(
        cred.user!,
        name: googleUser.displayName ?? '',
      );
    }
    return cred;
  }

  // ── Phone / OTP ──────────────────────────────────────────────────────────────

  Future<void> verifyPhone({
    required String phoneNumber,
    required void Function(PhoneAuthCredential) onAutoVerify,
    required void Function(FirebaseAuthException) onFailed,
    required void Function(String, int?) onCodeSent,
    required void Function(String) onTimeout,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: onAutoVerify,
      verificationFailed: onFailed,
      codeSent: (verificationId, resendToken) =>
          onCodeSent(verificationId, resendToken),
      codeAutoRetrievalTimeout: onTimeout,
      timeout: const Duration(seconds: 60),
    );
  }

  Future<UserCredential> signInWithOTP({
    required String verificationId,
    required String smsCode,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    final cred = await _auth.signInWithCredential(credential);
    if (cred.additionalUserInfo?.isNewUser ?? false) {
      await _createUserDoc(cred.user!, name: '');
    }
    return cred;
  }

  // ── LinkedIn OAuth ───────────────────────────────────────────────────────────
  // LinkedIn doesn't have a native Firebase provider.
  // Flow: open LinkedIn OAuth in WebView/browser → get access token
  // → call LinkedIn API for profile → create custom Firebase token via Cloud Function
  // → signInWithCustomToken
  // This is scaffolded here; the full implementation needs a Cloud Function.

  Future<UserCredential> signInWithLinkedInToken(String customToken) async {
    final cred = await _auth.signInWithCustomToken(customToken);
    if (cred.additionalUserInfo?.isNewUser ?? false) {
      await _createUserDoc(cred.user!, name: '');
    }
    return cred;
  }

  // ── Sign Out ─────────────────────────────────────────────────────────────────

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  Future<void> _createUserDoc(User user, {required String name}) async {
    final docRef = _db.collection('users').doc(user.uid);
    final exists = (await docRef.get()).exists;
    if (!exists) {
      final newUser = UserModel(
        uid: user.uid,
        email: user.email ?? '',
        displayName: name.isNotEmpty ? name : (user.displayName ?? ''),
        createdAt: DateTime.now(),
        lastActive: DateTime.now(),
      );
      await docRef.set(newUser.toFirestore());
    }
  }

  Future<void> updateOnlineStatus(bool isOnline) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).update({
      'isOnline': isOnline,
      'lastActive': FieldValue.serverTimestamp(),
    });
  }
}
