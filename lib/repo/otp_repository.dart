import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../data/api_urls.dart';
import '../data/base_api_client.dart';
import '../model/otp/otp_request.dart';
import '../model/otp/otp_response.dart';

class OtpRepository {
  final BaseApiClient _apiClient = BaseApiClient();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<OtpResponse> getOtps(OtpRequest request) async {
    try {
      // final String? token = await _storage.read(key: "auth_token");
      // debugPrint("Token: $token");
      //
      // final headers = {
      //   "Content-Type": "application/json",
      // };

      final response = await _apiClient.post<OtpResponse>(
        ApiConstants.verifyotp,
        request.toJson(),
        fromJson: (json) => OtpResponse.fromJson(json as Map<String, dynamic>),
      );

      return response;
    } catch (e) {
      throw FetchOtpsException('Failed to fetch OTP: $e');
    }
  }
}

class FetchOtpsException implements Exception {
  final String message;
  FetchOtpsException(this.message);

  @override
  String toString() => 'FetchOtpsException: $message';
}
