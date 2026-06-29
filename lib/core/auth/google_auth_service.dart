import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../constants/app_constants.dart';

final googleAuthServiceProvider = Provider<GoogleAuthService>((ref) {
  return GoogleAuthService();
});

class GoogleSignInResult {
  const GoogleSignInResult({required this.account, required this.accessToken});

  final GoogleSignInAccount account;
  final String accessToken;
}

class GoogleAuthService {
  GoogleAuthService({GoogleSignIn? googleSignIn})
    : _googleSignIn =
          googleSignIn ?? GoogleSignIn(scopes: AppConstants.googleScopes);

  final GoogleSignIn _googleSignIn;

  Future<GoogleSignInResult?> signIn() async {
    final account = await _googleSignIn.signIn();
    if (account == null) {
      return null;
    }

    final authentication = await account.authentication;
    final accessToken = authentication.accessToken;
    if (accessToken == null || accessToken.isEmpty) {
      throw GoogleSignInException('Google did not return an access token.');
    }

    return GoogleSignInResult(account: account, accessToken: accessToken);
  }

  Future<void> signOut() => _googleSignIn.signOut();
}

class GoogleSignInException implements Exception {
  GoogleSignInException(this.message);

  final String message;

  @override
  String toString() => message;
}
