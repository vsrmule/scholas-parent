import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:scholas/model/event/event_request.dart';
import 'package:scholas/model/event/event_response.dart';

import '../data/api_urls.dart';
import '../data/base_api_client.dart';

class EventRepository {
  final BaseApiClient _apiClient = BaseApiClient();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<List<EventResponse>> getEvents(EventRequest request) async {
    try {
      final String? token = await _storage.read(key: "auth_token");
      debugPrint("Token: $token");

      final headers = {
        "Content-Type": "application/json",
      };

      final response = await _apiClient.post<List<EventResponse>>(
        ApiConstants.events,
        request.toJson(),
        fromJson: (json) => 
            (json as List)
                .map(
                  (data) => EventResponse.fromJson(
                    data as Map<String, dynamic>,
                  ),
                )
                .toList(),

      );

      if (response.isEmpty) {
        debugPrint("No events found");
        throw NoEventsException('No events found.');
      }

      return response;
    } catch (e) {
      if (e is NoEventsException) rethrow;
      throw FetchEventsException('Failed to fetch events: $e');
    }
  }
}

class NoEventsException implements Exception {
  final String message;
  NoEventsException(this.message);
  @override
  String toString() => 'NoEventsException: $message';
}

class FetchEventsException implements Exception {
  final String message;
  FetchEventsException(this.message);
  @override
  String toString() => 'FetchEventsException: $message';
}
