import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart'; 
import 'package:measure_me/core/constants/api_constants.dart';
import 'package:measure_me/core/network/api_client.dart';
import 'package:measure_me/features/auth/data/auth_repository.dart';

// --- PROVIDERS ---
final userRepositoryProvider = Provider((ref) => UserRepository(
  ref.read(apiClientProvider).client,
  ref.read(storageProvider),
));

// --- THIS IS THE MISSING PROVIDER ---
final currentUserProvider = FutureProvider((ref) => ref.read(userRepositoryProvider).getCurrentUser());

class UserModel {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? profileImageUrl;
  final String? phoneNumber;
  final String? bvn;
  final String? country;
  final String? city;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.profileImageUrl,
    this.phoneNumber,
    this.bvn,
    this.country,
    this.city,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? json['Id'] ?? '',
      firstName: json['firstName'] ?? json['FirstName'] ?? '',
      lastName: json['lastName'] ?? json['LastName'] ?? '',
      email: json['email'] ?? json['Email'] ?? '',
      profileImageUrl: json['imageUrl'] ?? json['profileImage'] ?? json['ImageUrl'],
      phoneNumber: json['phoneNumber'] ?? json['PhoneNumber'],
      bvn: json['bvn'] ?? json['Bvn'],
      country: json['country'] ?? json['Country'],
      city: json['city'] ?? json['City'],
    );
  }
}

class UserRepository {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  UserRepository(this._dio, this._storage);

  Future<UserModel> getCurrentUser() async {
    try {
      final userId = await _storage.read(key: 'user_id'); 
      final response = await _dio.get('${ApiConstants.users}/$userId');
      return UserModel.fromJson(response.data['data'] ?? response.data);
    } catch (e) {
      debugPrint("Get User Error: $e");
      return UserModel(id: '0', firstName: 'User', lastName: 'Name', email: 'user@measure.me');
    }
  }

  Future<void> updateProfile({
    required String phoneNumber,
    String? bvn,
    required String country,
    required String city,
  }) async {
    try {
      final userId = await _storage.read(key: 'user_id');
      await _dio.put(ApiConstants.users + '/update-user', data: {
        'Id': userId,
        'PhoneNumber': phoneNumber,
        'Bvn': bvn,
        'Country': country,
        'City': city,
      });
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> updateProfileImage(XFile imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final fileName = imageFile.name;

      FormData formData = FormData.fromMap({
        "file": MultipartFile.fromBytes(bytes, filename: fileName),
      });

      await _dio.put(ApiConstants.users + '/image', data: formData);
    } catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(dynamic error) {
    if (error is DioException) return error.response?.data?.toString() ?? 'Unknown API Error';
    return error.toString();
  }
}