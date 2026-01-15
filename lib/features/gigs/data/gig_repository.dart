import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:measure_me/core/constants/api_constants.dart';
import 'package:measure_me/core/network/api_client.dart';
import 'package:measure_me/features/auth/data/auth_repository.dart';

final gigRepositoryProvider = Provider((ref) => GigRepository(
  ref.read(apiClientProvider).client,
  ref.read(storageProvider),
));

class MeasurementModel {
  final String id;
  final String title;
  final String description;
  final double budget;
  final String status;
  final DateTime createdDate;
  final String address;
  final String? landmark;
  final String? ownerId;

  // Helpers
  bool get isLive => status == 'Open';
  bool get isArchived => status == 'Archived';
  bool get isAccepted => status == 'Accepted';
  bool get isCompleted => status == 'Completed';

  MeasurementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.budget,
    required this.status,
    required this.createdDate,
    required this.address,
    this.landmark,
    this.ownerId,
  });

  factory MeasurementModel.fromJson(Map<String, dynamic> json) {
    String parseStatus(dynamic val) {
      if (val == 1) return 'Open';
      if (val == 2) return 'Archived';
      if (val == 3) return 'Accepted';
      if (val == 4) return 'Completed';
      return 'Open';
    }

    double parseDouble(dynamic val) {
      if (val == null) return 0.0;
      return double.tryParse(val.toString()) ?? 0.0;
    }

    return MeasurementModel(
      id: (json['id'] ?? json['Id'] ?? json['measurementRequestId'] ?? '0').toString(),
      title: (json['title'] ?? json['Title'] ?? 'Untitled Gig').toString(),
      description: (json['description'] ?? json['Description'] ?? '').toString(),
      budget: parseDouble(json['price'] ?? json['Price'] ?? json['budget'] ?? json['Budget']),
      status: parseStatus(json['measurementStatus'] ?? json['status'] ?? json['Status']),
      createdDate: DateTime.tryParse(json['createdDate'] ?? json['CreatedDate'] ?? '') ?? DateTime.now(),
      address: (json['location'] ?? json['Location'] ?? json['address'] ?? 'No Address').toString(),
      landmark: (json['nearestLandMark'] ?? json['NearestLandMark'])?.toString(),
      ownerId: (json['requesterId'] ?? json['userId'] ?? json['UserId'] ?? json['ownerId'])?.toString(),
    );
  }
}

class GigRepository {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  GigRepository(this._dio, this._storage);

  List _extractList(dynamic responseData) {
    if (responseData == null) return [];
    if (responseData is List) return responseData;
    if (responseData is Map<String, dynamic>) {
      if (responseData['items'] is List) return responseData['items'];
      if (responseData['data'] is List) return responseData['data'];
      if (responseData['result'] is List) return responseData['result'];
    }
    return [];
  }

  // --- HOME SCREEN (All Users, Live Only) ---
  Future<List<MeasurementModel>> getMeasurements() async {
    try {
      final response = await _dio.get(
        ApiConstants.measurement,
        queryParameters: {'pageSize': 100} // Get everything
      );
      
      final allGigs = _extractList(response.data).map((e) => MeasurementModel.fromJson(e)).toList();
      
      // Filter: Show only Open/Live gigs on Home
      return allGigs.where((g) => g.isLive).toList();
    } catch (e) {
      return [];
    }
  }

  // --- MY GIGS SCREEN (Filtered locally by ID) ---
  Future<List<MeasurementModel>> getMyPostedGigs() async {
    try {
      final userId = await _storage.read(key: 'user_id');
      
      // 1. Get ALL gigs from the system (Since /for-user is broken)
      final response = await _dio.get(
        ApiConstants.measurement,
        queryParameters: {'pageSize': 100} 
      );
      
      final allGigs = _extractList(response.data).map((e) => MeasurementModel.fromJson(e)).toList();

      // 2. Filter: Only return gigs where OwnerID matches Current User
      return allGigs.where((g) => g.ownerId == userId).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> createMeasurement({
    required String title,
    required String description,
    required double budget,
    required String address,
    required String landmark,
    required bool isLive,
  }) async {
    try {
      final userId = await _storage.read(key: 'user_id');
      
      final payload = {
        "requesterId": userId,
        "title": title,
        "description": description,
        "location": address,
        "price": budget,
        "unit": 0,
        "nearestLandMark": landmark,
        "measurementStatus": isLive ? 1 : 2 
      };

      await _dio.post(ApiConstants.measurement, data: payload);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> updateMeasurement({
    required String id, 
    required String title, 
    required String description, 
    required double budget, 
    required String address,
    required int statusInt,
  }) async {
    try {
      await _dio.put(ApiConstants.measurement, data: {
        'id': id,
        'title': title,
        'description': description,
        'price': budget,
        'location': address,
        'measurementStatus': statusInt,
        'unit': 0,
      });
    } catch (e) {
       throw _handleError(e);
    }
  }

  Future<void> deleteMeasurement(String id) async {
    try {
      await _dio.delete('${ApiConstants.measurement}/$id');
    } catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(dynamic error) {
    if (error is DioException) return 'Error: ${error.response?.statusCode}';
    return error.toString();
  }
}