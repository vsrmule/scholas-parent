import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/svg.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../page_routing/app_routes.dart';
import '../repo/login_repository.dart';
import '../model/login/login_response.dart';
import '../viewModel/otp_view_model.dart';

class ValidateOtpScreen extends StatefulWidget {
  final String mobileNumber;

  const ValidateOtpScreen({
    super.key,
    required this.mobileNumber,
  });

  @override
  State<ValidateOtpScreen> createState() => _ValidateOtpScreenState();
}

class _ValidateOtpScreenState extends State<ValidateOtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _otpController = TextEditingController();
  final LoginRepository _loginRepository = LoginRepository();
  final OtpViewModel _otpViewModel = OtpViewModel(); // add as a field

  bool isButtonEnabled = false;
  bool isResendDisabled = false;
  bool isInvalidOtp = false;
  int _resendCountdown = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _otpController.addListener(() {
      setState(() {
        isButtonEnabled = _otpController.text.length == 6;
        if (isInvalidOtp) isInvalidOtp = false; // reset on typing
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _startResendCountdown() {
    setState(() {
      isResendDisabled = true;
      _resendCountdown = 60;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_resendCountdown > 0) {
          _resendCountdown--;
        } else {
          isResendDisabled = false;
          _timer?.cancel();
        }
      });
    });
  }

  Future<void> _resendOtp() async {
    // Call same API that sends the OTP (LoginRepository.login)
    try {
      setState(() {
        isResendDisabled = true; // avoid double taps
      });

      // Optional: show a small loading indicator
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Resending OTP...')),
      );

      LoginResponse response =
      await _loginRepository.login(widget.mobileNumber);

      // response.message presence indicates API result — adjust per your API
      if (response.message != null) {
        // success
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP resent successfully')),
        );

        // restart countdown
        _startResendCountdown();

        // save loginResponse (optional) — keep existing behaviour if you want
        const storage = FlutterSecureStorage();
        await storage.write(key: 'loginResponse', value: response.toJson().toString());
      } else {
        // failed to resend
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to resend OTP: ${response.message ?? 'Unknown error'}')),
        );
        setState(() {
          isResendDisabled = false;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error resending OTP: $e')),
      );
      setState(() {
        isResendDisabled = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                // Background gradient and image
                Container(
                  width: double.infinity,
                  height: 420,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF0461FE),
                        Color(0xFF0461FE),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: SvgPicture.asset(
                    'assets/loginbg.svg',
                    width: double.infinity,
                    height: 300,
                    fit: BoxFit.cover,
                  ),
                ),

                // Back Arrow positioned at the top-left corner
                Positioned(
                  top: 40,
                  left: 16,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ),

                // Centered Content
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 100),
                    SvgPicture.asset(
                      'assets/logo.svg',
                      height: 120,
                      fit: BoxFit.cover,
                    ),
                    const SizedBox(height: 20),
                    const SizedBox(height: 120),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      alignment: Alignment.centerLeft,
                      child: const Text(
                        "Validate OTP",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 10),
                    const Text(
                      "Please enter the code received to your\nRegistered Mobile",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),

                    // PIN / OTP field — length 6 (six boxes)
                    PinCodeTextField(
                      appContext: context,
                      controller: _otpController,
                      length: 6,
                      obscureText: false,
                      animationType: AnimationType.fade,
                      pinTheme: PinTheme(
                        shape: PinCodeFieldShape.box,
                        borderRadius: BorderRadius.circular(5),
                        inactiveColor:
                        isInvalidOtp ? Colors.red : const Color(0xFF857979),
                        activeColor:
                        isInvalidOtp ? Colors.red : const Color(0xFF857979),
                        selectedColor:
                        isInvalidOtp ? Colors.red : const Color(0xFF857979),
                        fieldWidth: 40,
                        fieldHeight: 40,
                      ),
                      cursorColor: Colors.black,
                      animationDuration: const Duration(milliseconds: 300),
                      keyboardType: TextInputType.number,
                      enableActiveFill: false,
                      onChanged: (value) {
                        setState(() {
                          isButtonEnabled = value.length == 6;
                          if (isInvalidOtp) isInvalidOtp = false;
                        });
                      },
                      onCompleted: (value) {
                        setState(() {
                          isButtonEnabled = value.length == 6;
                        });
                      },
                    ),

                    if (isInvalidOtp)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Align(
                          alignment: Alignment.center,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 6),
                              color: Colors.red.shade100,
                              child: const Text(
                                'Invalid Code',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 50),

                    Align(
                      alignment: Alignment.center,
                      child: TextButton(
                        onPressed: isResendDisabled
                            ? null
                            : () async {
                          await _resendOtp();
                        },
                        child: Text(
                          isResendDisabled
                              ? "Resend in $_resendCountdown sec"
                              : "Resend Code",
                          style: TextStyle(
                              color:
                              isResendDisabled ? Colors.grey : Colors.blue),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isButtonEnabled
                              ? const Color(0xFF0461FE)
                              : Colors.grey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: isButtonEnabled
                            ? () async {
                          // hide keyboard
                          FocusScope.of(context).unfocus();

                          final isValid = await _otpViewModel.validateOtp(
                            mobileNumber: widget.mobileNumber,
                            otpCode: _otpController.text.trim(),
                          );

                          if (isValid) {
                            // navigate on success
                            if (!mounted) return;
                            Navigator.pushNamed(context, AppRoutes.home);
                          } else {
                            // show error UI
                            setState(() {
                              isInvalidOtp = true;
                            });

                            final err = _otpViewModel.errorMessage ?? 'Invalid OTP';
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                          }
                        }
                            : null,
                        child: const Text(
                          "Submit",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
