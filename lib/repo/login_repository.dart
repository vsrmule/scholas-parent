import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../data/api_urls.dart';
import '../data/base_api_client.dart';
import '../model/login/login_request.dart';
import '../model/login/login_response.dart';

class LoginRepository {
  final BaseApiClient _apiClient = BaseApiClient();
  final storage = const FlutterSecureStorage();
  // Login method using BaseApiClient
  Future<LoginResponse> login(String mobilenumber) async {
    try {
      final headers = {"Content-Type": "application/json"};
      final response = await _apiClient.get<LoginResponse>(
        "${ApiConstants.login}?phonenumber=$mobilenumber", // Your login endpoint
        fromJson: (json) => LoginResponse.fromJson(json),
        headers: headers, // Parse response
        isJson: true,
      );
      return response;
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }
}
