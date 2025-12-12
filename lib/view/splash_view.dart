import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';
import 'package:simple_animations/simple_animations.dart';

import '../page_routing/app_routes.dart';
import '../utils/animation_utils.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigateAfterDelay();
    });
    // Set the status bar color
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.blue, // Same as your navbar or app theme
        statusBarIconBrightness: Brightness.light, // Light icons for dark status bar
      ),
    );
  }

  Future<void> _navigateAfterDelay() async {
    await Future.delayed(const Duration(seconds: 2));
    const storage = FlutterSecureStorage();
    final userExists = await storage.read(key: 'userloggedin');

    if (!mounted) return;

    if (userExists == 'true') {
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0461FE),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo with combined animations
            AnimationUtils.fadeIn(
              AnimationUtils.scale(
                SvgPicture.asset(
                  'assets/logo.svg',
                  width: 200,
                ),
                duration: const Duration(milliseconds: 800),
              ),
              duration: const Duration(milliseconds: 1000),
            ),
            const SizedBox(height: 30),
            // Animated text or loading indicator
            AnimationUtils.fadeSlideIn(
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
              duration: const Duration(milliseconds: 800),
              beginOffset: const Offset(0, 20),
            ),
          ],
        ),
      ),
    );
  }
}
