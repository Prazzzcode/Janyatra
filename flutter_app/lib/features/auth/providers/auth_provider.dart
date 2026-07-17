import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/user.dart';
import '../../../core/services/firebase_service.dart';

class AuthState {
  final fb.User? firebaseUser;
  final AppUser? appUser;
  final bool isLoading;
  final String? error;

  /// True once Firebase has confirmed an SMS code is on its way (the `codeSent`
  /// callback fired). The login screen waits for this before it moves to the OTP
  /// screen — otherwise it would strand the user on a screen whose "Verify"
  /// button has no verificationId to redeem.
  final bool codeSent;

  /// False until Firebase has reported its restored session (or lack of one).
  /// The router shows a splash rather than bouncing a returning user to /login.
  final bool initialized;

  const AuthState({
    this.firebaseUser,
    this.appUser,
    this.isLoading = false,
    this.error,
    this.codeSent = false,
    this.initialized = false,
  });

  AuthState copyWith({
    fb.User? firebaseUser,
    AppUser? appUser,
    bool? isLoading,
    String? error,
    bool? codeSent,
    bool? initialized,
  }) {
    return AuthState(
      firebaseUser: firebaseUser ?? this.firebaseUser,
      appUser: appUser ?? this.appUser,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      codeSent: codeSent ?? this.codeSent,
      initialized: initialized ?? this.initialized,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final FirebaseService _firebaseService = FirebaseService();
  String? _verificationId;
  String? _pendingPhone;

  AuthNotifier() : super(const AuthState()) {
    _auth.authStateChanges().listen(_onAuthChanged);
  }

  void _onAuthChanged(fb.User? user) {
    if (user != null) {
      state = state.copyWith(
          firebaseUser: user, isLoading: true, initialized: true);
      _loadAppUser(user.uid);
    } else {
      state = const AuthState(initialized: true);
    }
  }

  Future<void> _loadAppUser(String uid) async {
    try {
      final appUser = await _firebaseService.getUser(uid);
      state = state.copyWith(appUser: appUser, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Kicks off phone verification and does not return until Firebase has
  /// actually reported an outcome — a code was sent, the number auto-verified,
  /// or it failed. The returned future resolving means the UI can safely read
  /// [AuthState.codeSent] / [AuthState.error] and act; before this fix it
  /// returned while `codeSent` was still pending, so the OTP screen opened with
  /// no verificationId and every code was rejected with "request an OTP first".
  Future<void> signInWithPhone(String phoneNumber) async {
    _pendingPhone = phoneNumber;
    state = state.copyWith(isLoading: true, codeSent: false);

    // Completes on the FIRST callback to fire, whichever it is.
    final settled = Completer<void>();
    void settle() {
      if (!settled.isCompleted) settled.complete();
    }

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: '+977$phoneNumber',
        timeout: const Duration(seconds: 60),
        verificationCompleted: (credential) async {
          // Android auto-retrieval: the SMS was read for the user. Sign in
          // directly; the OTP field is skipped on the next screen.
          try {
            await _auth.signInWithCredential(credential);
          } catch (_) {/* falls through to manual entry */}
          settle();
        },
        verificationFailed: (e) {
          state = state.copyWith(
            isLoading: false,
            error: e.message ?? 'Could not send the code. Try again.',
          );
          settle();
        },
        codeSent: (verificationId, _) {
          _verificationId = verificationId;
          state = state.copyWith(isLoading: false, codeSent: true);
          settle();
        },
        // Auto-retrieval gave up, but the code is still valid for manual entry.
        codeAutoRetrievalTimeout: (verificationId) {
          _verificationId = verificationId;
        },
      );
      await settled.future;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Re-sends the code to the number the user is already verifying. Backs the
  /// "Resend" button on the OTP screen.
  Future<void> resendOtp() async {
    final phone = _pendingPhone;
    if (phone == null) return;
    await signInWithPhone(phone);
  }

  Future<void> verifyOtp(String otp) async {
    final verificationId = _verificationId;
    if (verificationId == null) {
      state = state.copyWith(error: 'Request an OTP first');
      return;
    }

    state = state.copyWith(isLoading: true);
    try {
      final credential = fb.PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );
      await _auth.signInWithCredential(credential);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> createProfile(String name, UserType type) async {
    final user = _auth.currentUser;
    if (user == null) return;

    state = state.copyWith(isLoading: true);
    try {
      final appUser = AppUser(
        uid: user.uid,
        name: name,
        phone: user.phoneNumber?.replaceFirst('+977', '') ?? '',
        type: type,
        balance: 0,
        cardUids: const [],
        settings: const UserSettings(),
        createdAt: DateTime.now(),
      );
      await _firebaseService.createUser(appUser);
      state = state.copyWith(appUser: appUser, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> linkCard(String cardUid, UserType type) async {
    final user = _auth.currentUser;
    final appUser = state.appUser;
    if (user == null || appUser == null) return;

    state = state.copyWith(isLoading: true);
    try {
      await _firebaseService.linkCard(cardUid, user.uid, type);
      state = state.copyWith(
        appUser: appUser.copyWith(cardUids: [...appUser.cardUids, cardUid]),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> signOut() async {
    // Drop the pending OTP session too. Leaving it behind means a stale
    // verificationId can be redeemed against whoever logs in next.
    _verificationId = null;
    _pendingPhone = null;
    state = const AuthState(initialized: true);
    await _auth.signOut();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
