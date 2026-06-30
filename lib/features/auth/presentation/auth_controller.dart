import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/auth/google_auth_service.dart';
import '../../../core/preferences/app_preferences.dart';

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) {
    return AuthController(
      ref.watch(googleAuthServiceProvider),
      AppPreferences(),
    );
  },
);

final accessTokenProvider = Provider<String?>((ref) {
  return ref.watch(authControllerProvider).accessToken;
});

class AuthState {
  const AuthState({
    this.account,
    this.accessToken,
    this.isLoading = false,
    this.errorMessage,
  });

  final GoogleSignInAccount? account;
  final String? accessToken;
  final bool isLoading;
  final String? errorMessage;

  bool get isSignedIn => account != null && accessToken != null;

  AuthState copyWith({
    GoogleSignInAccount? account,
    String? accessToken,
    bool? isLoading,
    String? errorMessage,
    bool clearSession = false,
    bool clearError = false,
  }) {
    return AuthState(
      account: clearSession ? null : account ?? this.account,
      accessToken: clearSession ? null : accessToken ?? this.accessToken,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._googleAuthService, this._preferences)
    : super(const AuthState());

  final GoogleAuthService _googleAuthService;
  final AppPreferences _preferences;

  Future<bool> signIn() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _googleAuthService.signIn();
      if (result == null) {
        state = state.copyWith(isLoading: false);
        return false;
      }

      await _preferences.saveGoogleAccessToken(result.accessToken);

      state = AuthState(
        account: result.account,
        accessToken: result.accessToken,
      );
      return true;
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
      return false;
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true, clearError: true);
    await _googleAuthService.signOut();
    await _preferences.deleteGoogleAccessToken();
    state = const AuthState();
  }
}
