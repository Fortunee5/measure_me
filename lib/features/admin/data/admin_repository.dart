import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:measure_me/core/constants/api_constants.dart';
import 'package:measure_me/core/network/api_client.dart';
import 'package:measure_me/features/auth/data/auth_repository.dart';
import 'package:measure_me/features/user/data/user_repository.dart';

final adminRepositoryProvider = Provider((ref) => AdminRepository(ref.read(apiClientProvider).client));

class AdminRepository {
  final Dio _dio;
  AdminRepository(this._dio);

  // Helper to extract list from any JSON structure
  List _extractList(dynamic responseData) {
    if (responseData == null) return [];
    if (responseData is List) return responseData;
    if (responseData is Map<String, dynamic>) {
      if (responseData['data'] is List) return responseData['data'];
      if (responseData['Data'] is List) return responseData['Data'];
      if (responseData['items'] is List) return responseData['items'];
      if (responseData['result'] is List) return responseData['result'];
    }
    return [];
  }

  // Get All Users
  Future<List<UserModel>> getAllUsers() async {
    try {
      final response = await _dio.get(ApiConstants.users);
      final List rawList = _extractList(response.data);
      return rawList.map((e) => UserModel.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to load users');
    }
  }

  // Delete/Block User
  Future<void> blockUser(String userId) async {
    try {
      // Assuming update-user endpoint is used to deactivate
      await _dio.put('${ApiConstants.users}/update-user', data: {
        'id': userId,
        'isActive': false, 
      });
    } catch (e) {
      throw Exception('Failed to block user');
    }
  }

  // Delete Gig (Admin Privilege)
  Future<void> deleteGig(String gigId) async {
    try {
      await _dio.delete('${ApiConstants.measurement}/$gigId');
    } catch (e) {
      throw Exception('Failed to delete gig');
    }
  }
}