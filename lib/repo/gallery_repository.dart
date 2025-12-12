import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:scholas/model/gallery/gallery_response.dart';

import '../data/api_urls.dart';
import '../data/base_api_client.dart';

class GalleryRepository {
  final BaseApiClient _apiClient = BaseApiClient();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<GalleryResponse> getGallery(
    String schoolId,
    String folder,
  ) async {
    try {
      final String? token = await _storage.read(key: "auth_token");
      debugPrint("Token: $token");

      final headers = {
        "Content-Type": "application/json",
      };

      final response = await _apiClient.get<GalleryResponse>(
        "${ApiConstants.gallery}/$schoolId/$folder",
        fromJson: (json) => GalleryResponse.fromJson(json),
        headers: headers,
      );

      return response;
    } catch (e) {
      throw FetchGalleryException('Failed to fetch gallery: $e');
    }
  }
}

class FetchGalleryException implements Exception {
  final String message;
  FetchGalleryException(this.message);
  @override
  String toString() => 'FetchGalleryException: $message';
}
