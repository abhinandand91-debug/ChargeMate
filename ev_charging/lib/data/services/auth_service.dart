// lib/data/services/auth_service.dart
//
// MVP: Pure mock implementation — no Firebase dependency.
// To wire up real Firebase phone auth later, see README.md § Firebase Integration.
//
import 'package:logger/logger.dart';
import '../models/user_model.dart';

class AuthService {
  final _logger = Logger();

  /// Simulates sending an OTP. Always succeeds after 1 second.
  Future<void> sendOtp({
    required String phone,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
  }) async {
    try {
      _logger.i('Mock OTP sent to $phone');
      await Future.delayed(const Duration(seconds: 1));
      onCodeSent('mock_verification_id_${phone.replaceAll(' ', '')}');
    } catch (e) {
      onError(e.toString());
    }
  }

  /// Accepts any 6-digit code in demo mode.
  Future<UserModel?> verifyOtp({
    required String verificationId,
    required String otp,
  }) async {
    try {
      if (otp.length == 6) {
        _logger.i('Mock OTP verified successfully');
        return const UserModel(
          id: 'mock_user_001',
          name: 'Arjun Sharma',
          phone: '+91 98765 43210',
          role: UserRole.user,
          isVerified: true,
        );
      }
      throw Exception('Invalid OTP — must be 6 digits');
    } catch (e) {
      _logger.e('OTP verification failed: $e');
      rethrow;
    }
  }

  /// No-op in mock mode.
  Future<void> signOut() async {
    _logger.i('Mock sign-out');
  }

  // ─── REAL FIREBASE (uncomment when ready) ───────────────────────────────
  // import 'package:firebase_auth/firebase_auth.dart';
  // final _auth = FirebaseAuth.instance;
  //
  // Future<void> sendOtp({...}) async {
  //   await _auth.verifyPhoneNumber(
  //     phoneNumber: phone,
  //     verificationCompleted: (c) async => await _auth.signInWithCredential(c),
  //     verificationFailed: (e) => onError(e.message ?? 'Error'),
  //     codeSent: (id, _) => onCodeSent(id),
  //     codeAutoRetrievalTimeout: (_) {},
  //   );
  // }
  //
  // Future<UserModel?> verifyOtp({required String verificationId, required String otp}) async {
  //   final credential = PhoneAuthProvider.credential(verificationId: verificationId, smsCode: otp);
  //   final result = await _auth.signInWithCredential(credential);
  //   final u = result.user;
  //   if (u == null) return null;
  //   return UserModel(id: u.uid, name: u.displayName ?? '', phone: u.phoneNumber ?? '');
  // }
  //
  // Future<void> signOut() => _auth.signOut();
  // ────────────────────────────────────────────────────────────────────────
}
