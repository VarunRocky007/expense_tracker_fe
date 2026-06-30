import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/preferences/app_preferences.dart';

final appPreferencesProvider = Provider<AppPreferences>((ref) {
  return AppPreferences();
});

final dashboardControllerProvider =
    StateNotifierProvider<DashboardController, DashboardState>((ref) {
      return DashboardController(ref.watch(appPreferencesProvider))..load();
    });

class DashboardState {
  const DashboardState({
    this.smsTrackingEnabled = false,
    this.isLoading = true,
    this.errorMessage,
  });

  final bool smsTrackingEnabled;
  final bool isLoading;
  final String? errorMessage;

  DashboardState copyWith({
    bool? smsTrackingEnabled,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DashboardState(
      smsTrackingEnabled: smsTrackingEnabled ?? this.smsTrackingEnabled,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class DashboardController extends StateNotifier<DashboardState> {
  DashboardController(this._preferences) : super(const DashboardState());

  final AppPreferences _preferences;

  Future<void> load() async {
    final enabled = await _preferences.isSmsTrackingEnabled();
    state = state.copyWith(
      smsTrackingEnabled: enabled,
      isLoading: false,
      clearError: true,
    );
  }

  Future<bool> enableSmsTracking() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final permissionStatus = await Permission.sms.request();

    if (!permissionStatus.isGranted) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'SMS permission is required to enable auto tracking.',
      );
      return false;
    }

    await _preferences.setSmsTrackingEnabled(true);
    state = state.copyWith(
      smsTrackingEnabled: true,
      isLoading: false,
      clearError: true,
    );
    return true;
  }

  Future<void> disableSmsTracking() async {
    state = state.copyWith(isLoading: true, clearError: true);
    await _preferences.setSmsTrackingEnabled(false);
    state = state.copyWith(
      smsTrackingEnabled: false,
      isLoading: false,
      clearError: true,
    );
  }
}
