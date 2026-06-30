import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  AppPreferences({
    FlutterSecureStorage? secureStorage,
    MethodChannel? nativeChannel,
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
       _nativeChannel =
           nativeChannel ??
           const MethodChannel('com.varun.expense_tracker_fe/secure_storage');

  static const _smsTrackingEnabledKey = 'smsTrackingEnabled';
  static const _googleAccessTokenKey = 'googleAccessToken';

  final FlutterSecureStorage _secureStorage;
  final MethodChannel _nativeChannel;

  Future<bool> isSmsTrackingEnabled() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_smsTrackingEnabledKey) ?? false;
  }

  Future<void> setSmsTrackingEnabled(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_smsTrackingEnabledKey, enabled);
  }

  Future<void> saveGoogleAccessToken(String accessToken) async {
    await _secureStorage.write(key: _googleAccessTokenKey, value: accessToken);
    await _invokeNative('saveGoogleAccessToken', {'accessToken': accessToken});
  }

  Future<void> deleteGoogleAccessToken() async {
    await _secureStorage.delete(key: _googleAccessTokenKey);
    await _invokeNative('deleteGoogleAccessToken');
  }

  Future<void> _invokeNative(
    String method, [
    Map<String, Object?>? arguments,
  ]) async {
    try {
      await _nativeChannel.invokeMethod<void>(method, arguments);
    } on MissingPluginException {
      // Native background SMS upload is Android-only.
    }
  }
}
