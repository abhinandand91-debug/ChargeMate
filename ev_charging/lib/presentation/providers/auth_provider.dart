// lib/presentation/providers/auth_provider.dart
//
// MVP: auth state is driven entirely by currentUserProvider (in-memory).
// No Firebase.initializeApp() required. See README for wiring up real Firebase.
//
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_model.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/mock_data_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// The single source of truth for who is logged in.
/// Starts as null (logged out). Updated by AuthNotifier.
final currentUserProvider = StateProvider<UserModel?>((ref) => null);

/// Derived stream used by the router to gate navigation.
/// Watches currentUserProvider — no Firebase call at all.
final authStateProvider = Provider<UserModel?>((ref) {
  return ref.watch(currentUserProvider);
});

// ─── Notifier ────────────────────────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final AuthService _authService;
  final StateController<UserModel?> _userController;

  AuthNotifier(this._authService, this._userController)
      : super(const AsyncValue.data(null));

  /// Step 1 of phone auth: send OTP. Returns verificationId on success.
  Future<String?> sendOtp(String phone) async {
    state = const AsyncValue.loading();
    String? verificationId;
    String? error;

    await _authService.sendOtp(
      phone: phone,
      onCodeSent: (id) => verificationId = id,
      onError: (e) => error = e,
    );

    if (error != null) {
      state = AsyncValue.error(error!, StackTrace.current);
      return null;
    }

    state = const AsyncValue.data(null);
    return verificationId;
  }

  /// Step 2 of phone auth: verify OTP. Returns true on success.
  Future<bool> verifyOtp(String verificationId, String otp) async {
    state = const AsyncValue.loading();
    try {
      final user = await _authService.verifyOtp(
        verificationId: verificationId,
        otp: otp,
      );
      if (user != null) {
        _userController.state = user;
        state = AsyncValue.data(user);
        return true;
      }
      return false;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _userController.state = null;
    state = const AsyncValue.data(null);
  }

  /// One-tap demo login — bypasses OTP entirely.
  void mockLogin() {
    final user = MockDataService.currentUser;
    _userController.state = user;
    state = AsyncValue.data(user);
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
  return AuthNotifier(
    ref.watch(authServiceProvider),
    ref.read(currentUserProvider.notifier),
  );
});
