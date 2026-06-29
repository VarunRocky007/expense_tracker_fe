class AppConstants {
  const AppConstants._();

  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  static const googleScopes = <String>[
    'email',
    'profile',
    'https://www.googleapis.com/auth/drive.file',
  ];
}
