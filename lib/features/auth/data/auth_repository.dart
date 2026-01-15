import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:measure_me/core/constants/api_constants.dart';
import 'package:measure_me/core/network/api_client.dart';

// Providers
final storageProvider = Provider((ref) => const FlutterSecureStorage());
final apiClientProvider = Provider((ref) => ApiClient(ref.read(storageProvider)));
final authRepositoryProvider = Provider((ref) => AuthRepository(ref.read(apiClientProvider).client, ref.read(storageProvider)));

class AuthRepository {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  AuthRepository(this._dio, this._storage);

 Future<void> login(String email, String password) async {
    try {
      final response = await _dio.post(ApiConstants.login, data: {
        'Email': email,
        'Password': password,
      });

      // DEBUG: Print the exact response from the server
      debugPrint("LOGIN RAW RESPONSE: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        String? token;
        
        // Try all possible casing for the token
        if (data is Map<String, dynamic>) {
           token = data['token'] ?? 
                   data['Token'] ?? 
                   data['jwToken'] ?? 
                   data['data']?['token'] ??
                   data['data']?['jwToken']; // Added extra check
        }

        if (token != null) {
          debugPrint("SAVING TOKEN: $token"); // Check if there are extra quotes here
          await _storage.write(key: 'auth_token', value: token);
          
          final userId = data['id'] ?? data['Id'] ?? data['data']?['id'];
          if (userId != null) {
            await _storage.write(key: 'user_id', value: userId.toString());
          }
        } else {
          debugPrint("ERROR: Could not find token in response.");
        }
      }
    } catch (e) {
      throw _handleError(e);
    }
  }

  // UPDATED: Added phoneNumber parameter
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber, // Added
    required String password,
  }) async {
    try {
      // Using FormData to satisfy the API validation
      final formData = FormData.fromMap({
        'FirstName': firstName,
        'LastName': lastName,
        'Email': email,
        'PhoneNumber': phoneNumber, // Added
        'Password': password,
        'ConfirmPassword': password,
        'UserType': 'User'
      });

      debugPrint('Register Payload: $firstName, $lastName, $email, $phoneNumber'); 

      await _dio.post(ApiConstants.register, data: formData);
      
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> verifyUser(String email, String otp) async {
    try {
      await _dio.post(ApiConstants.verifyUser, data: {
        'Email': email,
        'Otp': otp,
      });
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> forgotPassword(String email) async {
    try {
      await _dio.post(ApiConstants.forgetPassword, data: {'Email': email});
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> resetPassword(String email, String otp, String newPassword) async {
    try {
      await _dio.post(ApiConstants.resetPassword, data: {
        'Email': email,
        'Otp': otp,
        'NewPassword': newPassword,
        'ConfirmPassword': newPassword,
      });
    } catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(dynamic error) {
    if (error is DioException) {
      debugPrint('API Error: ${error.response?.statusCode} - ${error.response?.data}');
      final data = error.response?.data;
      if (data != null && data is Map<String, dynamic>) {
        if (data.containsKey('Message')) return data['Message'];
        if (data.containsKey('message')) return data['message'];
        
        if (data.containsKey('Errors')) {
          final errors = data['Errors'];
          if (errors is List && errors.isNotEmpty) {
            final firstError = errors.first;
            if (firstError is Map && firstError.containsKey('ErrorMessage')) {
              return firstError['ErrorMessage'];
            }
            return errors.first.toString();
          }
        }
        if (data.containsKey('errors')) {
          final errors = data['errors'];
          if (errors is Map) {
             final firstError = errors.values.first;
             if (firstError is List && firstError.isNotEmpty) {
               return firstError.first.toString();
             }
          }
        }
        if (data.containsKey('title')) return data['title'];
      }
      return 'Connection error or invalid data. Status: ${error.response?.statusCode}';
    }
    return error.toString();
  }
}