import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_urls.dart';

class BaseApiClient {
  late Dio _dio;
  final _storage = const FlutterSecureStorage();

  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  BaseApiClient() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 120),
      receiveTimeout: const Duration(seconds: 120),
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        String? authToken = await getToken();
        if (authToken != null && authToken.isNotEmpty && authToken != 'null') {
          options.headers['Authorization'] =
          authToken.startsWith("Bearer") ? authToken : "Bearer $authToken";
        } else {
          // ensure header not present at all
          options.headers.remove('Authorization');
        }

        // Basic request log (avoid jsonEncode of non-encodable types)
        log("""
[API Request]
URL: ${options.uri}
Method: ${options.method}
Headers: ${options.headers}
Query Parameters: ${options.queryParameters}
Body: ${options.data}
""");
        return handler.next(options);
      },
      onResponse: (response, handler) {
        log("""
[API Response]
URL: ${response.requestOptions.uri}
Status Code: ${response.statusCode}
Headers: ${response.headers}
Data: ${response.data}
""");
        return handler.next(response);
      },
      onError: (error, handler) {
        log("""
[API Error]
URL: ${error.requestOptions.uri}
Error: ${error.message}
Status Code: ${error.response?.statusCode}
Error Data: ${error.response?.data}
Error Headers: ${error.response?.headers}
""");
        return handler.next(error);
      },
    ));

    _dio.interceptors.add(LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: true,
      error: true,
    ));
  }

  Future<T> get<T>(
      String url, {
        required T Function(dynamic) fromJson,
        Map<String, dynamic>? queryParams,
        Map<String, String>? headers,
        bool isJson = true,
      }) async {
    try {
      final options = Options(
        headers: headers ?? {},
        contentType: isJson ? 'application/json' : 'application/octet-stream',
        followRedirects: true,
        validateStatus: (status) => status != null && status < 400,
      );

      Response response = await _dio.get(
        url,
        queryParameters: queryParams,
        options: options,
      );

      debugPrint("Response Data: ${response.data}");
      return _handleResponse(response, fromJson);
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  /// POST with automatic 307 redirect follow (follows server Location header once)
  Future<T> post<T>(
      String url,
      dynamic payload, {
        required T Function(dynamic) fromJson,
        Map<String, String>? headers,
        bool isFormData = false,
        bool isJson = true,
        bool isMultipart = false,
      }) async {
    try {
      final options = Options(
        headers: headers ?? {},
        contentType: isFormData
            ? 'application/x-www-form-urlencoded'
            : isJson
            ? 'application/json'
            : isMultipart
            ? 'multipart/form-data'
            : 'application/octet-stream',
        followRedirects: true,
        validateStatus: (status) => status != null && status < 400,
      );

      debugPrint("POST → $url");
      debugPrint("Headers: ${options.headers}");
      debugPrint("Payload: $payload");

      Response response;

      if (isMultipart) {
        response = await _dio.post(
          url,
          data: FormData.fromMap(payload),
          options: options,
        );
      } else {
        response = await _dio.post(url, data: payload, options: options);
      }

      // If server returns 307 redirect with Location header, follow it once
      if (response.statusCode == 307) {
        final String? location = response.headers.value('location');
        if (location != null && location.isNotEmpty) {
          debugPrint("307 received. Following redirect to: $location");

          // perform the same request to the redirected location
          if (isMultipart) {
            response = await _dio.post(
              location,
              data: FormData.fromMap(payload),
              options: options,
            );
          } else {
            response = await _dio.post(location, data: payload, options: options);
          }

          debugPrint("Redirect response Status Code: ${response.statusCode}");
          debugPrint("Redirect response Data: ${response.data}");
        } else {
          debugPrint("307 received but no Location header found.");
        }
      }

      return _handleResponse(response, fromJson);
    } on DioException catch (e) {
      debugPrint("DioException: ${e.message}");
      debugPrint("DioException Details: ${e.response?.data}");
      _handleError(e);
      rethrow;
    }
  }

  /// PUT
  Future<T> put<T>(
      String url, {
        dynamic payload,
        required T Function(dynamic) fromJson,
        Map<String, String>? headers,
        bool isJson = true,
      }) async {
    try {
      final options = Options(
        headers: headers ?? {},
        contentType: isJson ? 'application/json' : 'application/octet-stream',
        followRedirects: true,
        validateStatus: (status) => status != null && status < 400,
      );

      Response response = await _dio.put(url, data: payload, options: options);

      // Optional: handle 307 similarly for PUT if your server uses it
      if (response.statusCode == 307) {
        final String? location = response.headers.value('location');
        if (location != null && location.isNotEmpty) {
          response = await _dio.put(location, data: payload, options: options);
        }
      }

      return _handleResponse(response, fromJson);
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  /// POST WITHOUT JSON PARSING (returns raw data). Also follows 307 redirect if present.
  Future<dynamic> postWithoutJson(
      String url,
      dynamic payload, {
        Map<String, String>? headers,
        bool isFormData = false,
        bool isJson = true,
        bool isMultipart = false,
      }) async {
    try {
      final options = Options(
        headers: headers ?? {},
        contentType: isFormData
            ? 'application/x-www-form-urlencoded'
            : isJson
            ? 'application/json'
            : isMultipart
            ? 'multipart/form-data'
            : 'application/octet-stream',
        followRedirects: true,
        validateStatus: (status) => status != null && status < 400,
      );

      Response response;
      if (isMultipart) {
        response = await _dio.post(url,
            data: FormData.fromMap(payload), options: options);
      } else {
        response = await _dio.post(url, data: payload, options: options);
      }

      if (response.statusCode == 307) {
        final String? location = response.headers.value('location');
        if (location != null && location.isNotEmpty) {
          debugPrint("307 received. Following redirect to: $location (raw)");
          if (isMultipart) {
            response = await _dio.post(location,
                data: FormData.fromMap(payload), options: options);
          } else {
            response = await _dio.post(location, data: payload, options: options);
          }
        }
      }

      return response.data;
    } on DioException catch (e) {
      _handleError(e);
      return null;
    }
  }

  /// Response handler — treat 200/201 as success.
  /// Note: we follow redirects at call-site, so this should receive final response.
  T _handleResponse<T>(Response response, T Function(dynamic) fromJson) {
    final status = response.statusCode ?? 0;
    if (status == 200 || status == 201) {
      return fromJson(response.data);
    } else {
      throw Exception('Failed to load data: ${response.statusCode}');
    }
  }

  void _handleError(DioException error) {
    if (error.response != null) {
      final int statusCode = error.response?.statusCode ?? 0;
      switch (statusCode) {
        case 400:
          throw Exception('Bad Request: ${error.response?.data}');
        case 401:
          throw Exception('Unauthorized');
        case 500:
          throw Exception('Internal Server Error');
        default:
          throw Exception('An unknown error occurred: ${error.response?.data}');
      }
    } else {
      throw Exception('Network error or timeout');
    }
  }
}
