import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:measure_me/core/constants/api_constants.dart';

class ApiClient {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  ApiClient(this._storage)
      : _dio = Dio(BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        )) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // READ TOKEN BEFORE EVERY REQUEST
        final token = await _storage.read(key: 'auth_token');
        
        // Debugging Logs
        if (kDebugMode) {
          debugPrint("[ApiClient] Request: ${options.method} ${options.path}");
          debugPrint("[ApiClient] Token found: ${token != null}");
        }

        if (token != null) {
         final headerValue = 'Bearer $token';
          debugPrint("[ApiClient] Auth Header: ${headerValue.substring(0, 20)}...");
          options.headers['Authorization'] = 'Bearer $token';
        }
        
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        debugPrint("[ApiClient] Error Status: ${e.response?.statusCode}");
        return handler.next(e);
      },
    ));
  }

  Dio get client => _dio;
}