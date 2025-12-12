import 'package:flutter/material.dart';
import 'package:scholas/view/calender_view.dart';
import 'package:scholas/view/exam_reports.dart';
import 'package:scholas/view/time_table_view.dart';

import '../view/communication_view.dart';
import '../view/fee_view.dart';
import '../view/gallery_view.dart';
import '../view/home.dart';
import '../view/login.dart';
import '../view/onboarding.dart';
import '../view/splash_view.dart';
import '../view/validateotp.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();
  static Map<String, WidgetBuilder> get routes {
    return {
      AppRoutes.splash: (context) => const SplashView(),
      AppRoutes.onboard: (context) => const OnboardingScreen(),
      AppRoutes.login: (context) => const LoginScreen(),
      AppRoutes.otp: (context) => const ValidateOtpScreen(mobileNumber: '',),
      AppRoutes.home: (context) => const HomePage(),
      AppRoutes.timetable: (context) => const TimeTableView(),
      AppRoutes.examReports: (context) => const ExamReports(),
      AppRoutes.calender: (context) => const CalenderView(),
      AppRoutes.fee: (context) => const FeeView(),
      AppRoutes.gallery: (context) => const GalleryView(),
      AppRoutes.communication: (context) => const CommunicationView(),
    };
  }
}
