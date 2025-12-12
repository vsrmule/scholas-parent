import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../model/login/login_request.dart';
import '../model/login/login_response.dart';
import '../page_routing/app_routes.dart';
import '../repo/login_repository.dart';
import '../res/validation_alert.dart';
import '../utils/internet_check_dialog.dart';
import '../utils/internet_connectivity.dart';
import '../view/validateotp.dart';

class LoginViewModel with ChangeNotifier {
  TextEditingController mobileController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool rememberMe = false;

  void setRememberMe(bool value) {
    rememberMe = value;
    notifyListeners();
  }

  validateAndLogin(
    BuildContext context,
    TextEditingController emailController,
    TextEditingController passwordController,
  ) async {
    if (await isNetworkAvailable()) {
      // Simulate network request
      if (!context.mounted) return;
      await loginUser(emailController.text, context);
    } else {
      if (!context.mounted) return;
      InternetCheckAlert().showAlert(context);
    }
  }

  // Function to validate mobile number
  bool validateMobileNumber(String mobileNumber) {
    const validNumberPattern = r"^[6-9][0-9]{9}$";
    RegExp regExp = RegExp(validNumberPattern);

    return regExp.hasMatch(mobileNumber);
  }

  final LoginRepository _loginRepository = LoginRepository();
  bool _isLoading = false;
  String errorMessage = '';

  bool get getLoadingStatus => _isLoading;

  String get getErrorMessage => errorMessage;

  // Call the login method
  Future<void> loginUser(
    String mobilenumber,
    BuildContext context,
  ) async {
    try {
      _setLoading(true);

      LoginResponse response = await _loginRepository.login(mobilenumber);

      // Handle success response
      if (response.message != null) {
        if (!context.mounted) return;
       // _showSuccessDialog('Otp sent successfully', context);

        // await storage.write(
        //   key: 'auth_token',
        //   value:
        //       "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJtb2hhbi5iQHNjaG9sYXMuY29tIiwiZXhwIjoxNzQ3MTg2MDA2fQ.OYM6EtSMLlt-t5PBBVNN3xrC-XWib-XRsiO18ZtZvco",
        // );

        if (!context.mounted) return;
        // new: pass the mobile number when navigating
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ValidateOtpScreen(mobileNumber: mobilenumber),
          ),
        );

        // You can also navigate to the next screen
        // Navigator.pushNamed(context, '/otpVerification');
      } else {
        // Handle failure case (e.g., OTP not sent)
        if (!context.mounted) return;
        _showErrorDialog('Failed to send OTP: ${response.message}', context);
      }
    } catch (e) {
      // Handle any exceptions or network errors
      if (!context.mounted) return;
      _showErrorDialog('Incorrect Username/Password', context);
    } finally {
      _setLoading(false);
    }
  }

  // Helper to set loading state
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Show success message or dialog
  void _showSuccessDialog(String message, BuildContext context) {
    ValidationIoSAlert().showAlert(
      context,
      description: message,
    ); // Implement your success dialog or snackbar here
    debugPrint(message); // or use showDialog, showSnackBar, etc.
  }

  // Show error message or dialog
  void _showErrorDialog(String message, BuildContext context) {
    ValidationIoSAlert().showAlert(context, description: message);
    debugPrint(message); // or use showDialog, showSnackBar, etc.
  }

  LoginResponse? retrievedLoginResponse;
  LoginResponse? get getRetrievedLoginResponse => retrievedLoginResponse;
  getDataFromLogin() async {
    const storage = FlutterSecureStorage();
    final response = await storage.read(key: 'loginResponse');
    retrievedLoginResponse = LoginResponse.fromJson(jsonDecode(response ?? ""));
    notifyListeners();
  }
}
