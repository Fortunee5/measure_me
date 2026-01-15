import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart'; // For XFile
import 'package:measure_me/core/constants/api_constants.dart';
import 'package:measure_me/core/network/api_client.dart';
import 'package:measure_me/features/auth/data/auth_repository.dart';

final interactionRepositoryProvider = Provider((ref) => InteractionRepository(ref.read(apiClientProvider).client));

// UI Model for Bids/Applications
class ApplicationModel {
  final String id;
  final String status;
  final double proposedPrice;
  final String note;
  final String measurementRequestId;
  final String applicantName;

  ApplicationModel({
    required this.id,
    required this.status,
    required this.proposedPrice,
    required this.note,
    required this.measurementRequestId,
    this.applicantName = 'Applicant',
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      id: json['id'] ?? '',
      status: json['status'] ?? 'Pending',
      proposedPrice: (json['proposedPrice'] ?? 0).toDouble(),
      note: json['note'] ?? '',
      measurementRequestId: json['measurementRequestId'] ?? '',
      applicantName: json['user']?['firstName'] ?? 'Worker',
    );
  }
}

class SubmissionModel {
  final String id;
  final String notes;
  final String status;
  
  SubmissionModel({required this.id, required this.notes, required this.status});

  factory SubmissionModel.fromJson(Map<String, dynamic> json) {
    return SubmissionModel(
      id: json['id'] ?? '',
      notes: json['notes'] ?? '',
      status: json['status'] ?? 'Pending',
    );
  }
}

class InteractionRepository {
  final Dio _dio;
  InteractionRepository(this._dio);

  // --- Measurement Request Applications (Bidding) ---

  // Get apps received for MY gig
  Future<List<ApplicationModel>> getProposalsForGig(String gigId) async {
    try {
      final response = await _dio.get('${ApiConstants.measurementRequests}/for-measurement-request', queryParameters: {'measurementRequestId': gigId});
      final List data = response.data['data'] ?? [];
      return data.map((e) => ApplicationModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  // Get apps I sent
  Future<List<ApplicationModel>> getUserApplications() async {
    try {
      final response = await _dio.get('${ApiConstants.measurementRequests}/for-user');
      final List data = response.data['data'] ?? [];
      return data.map((e) => ApplicationModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  // Apply for a gig
  Future<void> applyForGig({required String gigId, required String note, required double price}) async {
    await _dio.post(ApiConstants.measurementRequests, data: {
      'MeasurementRequestId': gigId,
      'Note': note,
      'ProposedPrice': price,
    });
  }

  // Approve/Decline Application
  Future<void> reviewApplication(String applicationId, bool isApproved) async {
    await _dio.post('${ApiConstants.measurementRequests}/approve-or-decline', data: {
      'Id': applicationId,
      'Status': isApproved ? 'Approved' : 'Declined',
    });
  }

  // --- Submissions ---

  // Submit Work (Fixed to support File upload via separate call if needed, or update the UI to use XFile)
  // NOTE: I kept 'document' as File for compatibility with your existing SubmissionScreen, 
  // but internally we should move to XFile for web support. 
  // For now, let's make it compile.
  Future<void> submitMeasurement({
    required String assignmentId,
    required String notes,
    File? document, // Deprecated for web, but needed for compile fix
  }) async {
    try {
      // 1. Create Submission
      final response = await _dio.post(ApiConstants.submissions, data: {
        'MeasurementRequestId': assignmentId,
        'Notes': notes,
      });

      // 2. Upload if file exists (Only works on Mobile/Desktop with File)
      if (document != null) {
        final submissionId = response.data['id'] ?? response.data['data']['id'];
        String fileName = document.path.split('/').last;
        FormData formData = FormData.fromMap({
          "MeasurementSubmissionId": submissionId,
          "file": await MultipartFile.fromFile(document.path, filename: fileName),
        });
        await _dio.post('${ApiConstants.submissions}/upload', data: formData);
      }
    } catch (e) {
      throw Exception('Failed to submit: $e');
    }
  }

  // Approve Submission
  Future<void> approveOrDeclineSubmission(String submissionId, bool isApproved) async {
    await _dio.put('${ApiConstants.submissions}/approve-or-decline', data: {
      'Id': submissionId,
      'Status': isApproved ? 'Approved' : 'Declined',
    });
  }
}