import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../constants/app_constants.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final accessToken = ref.watch(accessTokenProvider);
  return ApiClient(accessToken: accessToken);
});

class ApiClient {
  ApiClient({
    required String? accessToken,
    String baseUrl = AppConstants.apiBaseUrl,
    Dio? dio,
  }) : dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: baseUrl,
               connectTimeout: const Duration(seconds: 15),
               receiveTimeout: const Duration(seconds: 20),
               headers: {
                 'Accept': 'application/json',
                 if (accessToken != null)
                   'Authorization': 'Bearer $accessToken',
               },
             ),
           );

  final Dio dio;
}
