import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../model/otp/otp_request.dart';
import '../model/otp/otp_response.dart';
import '../repo/otp_repository.dart';

class OtpViewModel with ChangeNotifier {
  final OtpRepository _repo;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  OtpViewModel({OtpRepository? repository}) : _repo = repository ?? OtpRepository();

  bool _isLoading = false;
  String? _errorMessage;
  OtpResponse? _otpResponse;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  OtpResponse? get otpResponse => _otpResponse;

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  void _setError(String? msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  /// Validates OTP by calling OtpRepository.getOtps.
  /// Returns true if validation succeeds, false otherwise.
  Future<bool> validateOtp({
    required String mobileNumber,
    required String otpCode,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final request = OtpRequest(
        phonenumber: mobileNumber,
        password: otpCode, // using `password` field as OTP (matches your request model)
        device: Platform.isAndroid ? 'android' : 'ios',
        fcmtoken: "test",
      );

      final OtpResponse response = await _repo.getOtps(request);

      // You should adjust these checks to match your API's actual success indicators.
      // Common patterns: response.message == "Success" or a status code inside response.
      final bool success = (response.message != null && response.message!.isNotEmpty);

      if (success) {
        _otpResponse = response;
        const storage = FlutterSecureStorage();
        await storage.write(key: 'userloggedin', value: 'true');
        await storage.write(
          key: 'loginResponse',
          value: jsonEncode(response.toJson()),
        );

        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'OTP validation failed');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }
}
