import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../models/user_model.dart';

// ── Services ──────────────────────────────────────────────────────────────────

final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final userServiceProvider = Provider<UserService>((ref) => UserService());

// ── Firebase auth state stream ────────────────────────────────────────────────

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// ── Current logged-in Firebase user ──────────────────────────────────────────

final currentFirebaseUserProvider = Provider<User?>((ref) {
  return ref.watch(authStateProvider).valueOrNull;
});

// ── Current user Firestore profile (live stream) ──────────────────────────────

final currentUserProfileProvider = StreamProvider<UserModel?>((ref) {
  final firebaseUser = ref.watch(currentFirebaseUserProvider);
  if (firebaseUser == null) return Stream.value(null);
  return ref.watch(userServiceProvider).currentUserStream();
});

// ── Auth notifier — handles all sign-in/sign-out actions ─────────────────────

class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  final AuthService _auth;
  AuthNotifier(this._auth) : super(const AsyncValue.data(null));

  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _auth.signUpWithEmail(
        email: email,
        password: password,
        name: name,
      );
      state = const AsyncValue.data(null);
      return true;
    } on FirebaseAuthException catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _auth.signInWithEmail(email: email, password: password);
      state = const AsyncValue.data(null);
      return true;
    } on FirebaseAuthException catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    state = const AsyncValue.loading();
    try {
      final result = await _auth.signInWithGoogle();
      state = const AsyncValue.data(null);
      return result != null;
    } on FirebaseAuthException catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    state = const AsyncValue.data(null);
  }

  String friendlyError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'No account found with this email.';
        case 'wrong-password':
          return 'Incorrect password. Try again.';
        case 'email-already-in-use':
          return 'This email is already registered.';
        case 'weak-password':
          return 'Password must be at least 6 characters.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'network-request-failed':
          return 'No internet connection. Check your network.';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';
        default:
          return error.message ?? 'Something went wrong.';
      }
    }
    return 'Something went wrong. Please try again.';
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider));
});

// ── Phone OTP notifier ────────────────────────────────────────────────────────

class PhoneAuthNotifier extends StateNotifier<PhoneAuthState> {
  final AuthService _auth;
  PhoneAuthNotifier(this._auth) : super(const PhoneAuthState.idle());

  Future<void> sendOTP(String phoneNumber) async {
    state = const PhoneAuthState.loading();
    await _auth.verifyPhone(
      phoneNumber: phoneNumber,
      onAutoVerify: (credential) async {
        await FirebaseAuth.instance.signInWithCredential(credential);
        state = const PhoneAuthState.verified();
      },
      onFailed: (e) => state = PhoneAuthState.error(e.message ?? 'Verification failed'),
      onCodeSent: (verificationId, _) => state = PhoneAuthState.codeSent(verificationId),
      onTimeout: (_) => state = PhoneAuthState.error('Verification timed out'),
    );
  }

  Future<bool> verifyOTP({
    required String verificationId,
    required String smsCode,
  }) async {
    state = const PhoneAuthState.loading();
    try {
      await _auth.signInWithOTP(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      state = const PhoneAuthState.verified();
      return true;
    } on FirebaseAuthException catch (e) {
      state = PhoneAuthState.error(e.message ?? 'Invalid OTP');
      return false;
    }
  }
}

// Simple sealed-class-style state for phone auth
class PhoneAuthState {
  final String? verificationId;
  final String? error;
  final bool isLoading;
  final bool isVerified;
  final bool codeSent;

  const PhoneAuthState._({
    this.verificationId,
    this.error,
    this.isLoading = false,
    this.isVerified = false,
    this.codeSent = false,
  });

  const factory PhoneAuthState.idle() = _Idle;
  const factory PhoneAuthState.loading() = _Loading;
  factory PhoneAuthState.codeSent(String id) = _CodeSent;
  factory PhoneAuthState.error(String msg) = _Error;
  const factory PhoneAuthState.verified() = _Verified;
}

class _Idle extends PhoneAuthState {
  const _Idle() : super._();
}

class _Loading extends PhoneAuthState {
  const _Loading() : super._(isLoading: true);
}

class _CodeSent extends PhoneAuthState {
  _CodeSent(String id) : super._(verificationId: id, codeSent: true);
}

class _Error extends PhoneAuthState {
  _Error(String msg) : super._(error: msg);
}

class _Verified extends PhoneAuthState {
  const _Verified() : super._(isVerified: true);
}

final phoneAuthProvider = StateNotifierProvider<PhoneAuthNotifier, PhoneAuthState>((ref) {
  return PhoneAuthNotifier(ref.watch(authServiceProvider));
});
