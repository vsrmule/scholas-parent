import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:scholas/model/communication/communication_response.dart';

import '../data/api_urls.dart';
import '../data/base_api_client.dart';

class CommunicationRepository {
  final BaseApiClient _apiClient = BaseApiClient();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<List<CommunicationResponse>> getCommunication(String studentId) async {
    try {
      final String? token = await _storage.read(key: "auth_token");
      debugPrint("Token: $token");

      final headers = {
        "Content-Type": "application/json",
      };

      final response = await _apiClient.get<List<CommunicationResponse>>(
        "${ApiConstants.communication}?_student_id=$studentId",
        fromJson: (json) => 
            (json as List)
                .map(
                  (data) => CommunicationResponse.fromJson(
                    data as Map<String, dynamic>,
                  ),
                )
                .toList(),
        headers: headers,
      );

      if (response.isEmpty) {
        debugPrint("No communication data found");
        throw NoCommunicationDataException('No communication data found.');
      }

      return response;
    } catch (e) {
      if (e is NoCommunicationDataException) rethrow;
      throw FetchCommunicationException('Failed to fetch communication data: $e');
    }
  }
}

class NoCommunicationDataException implements Exception {
  final String message;
  NoCommunicationDataException(this.message);
  @override
  String toString() => message;
}

class FetchCommunicationException implements Exception {
  final String message;
  FetchCommunicationException(this.message);
  @override
  String toString() => message;
}
