import 'package:flutter/material.dart';
import 'package:scholas/page_routing/app_routes.dart';
import 'package:scholas/utils/animation_utils.dart';
import 'package:scholas/view/calender_view.dart';
import 'package:scholas/view/communication_view.dart';
import 'package:scholas/view/exam_reports.dart';
import 'package:scholas/view/fee_view.dart';
import 'package:scholas/view/gallery_view.dart';
import 'package:scholas/view/home.dart';
import 'package:scholas/view/login.dart';
import 'package:scholas/view/onboarding.dart';
import 'package:scholas/view/splash_view.dart';
import 'package:scholas/view/time_table_view.dart';
import 'package:scholas/view/validateotp.dart';

class CustomRouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.initial:
      case AppRoutes.splash:
        return CustomPageRoute(
          page: const SplashView(),
          settings: settings,
        );
      case AppRoutes.onboard:
        return CustomPageRoute(
          page: const OnboardingScreen(),
          settings: settings,
        );
      case AppRoutes.login:
        return CustomPageRoute(
          page: const LoginScreen(),
          settings: settings,
        );
      case AppRoutes.otp:
        return CustomPageRoute(
          page: const ValidateOtpScreen(mobileNumber: '',),
          settings: settings,
        );
      case AppRoutes.home:
        return CustomPageRoute(
          page: const HomePage(),
          settings: settings,
        );
      case AppRoutes.timetable:
        return CustomPageRoute(
          page: const TimeTableView(),
          settings: settings,
        );
      case AppRoutes.examReports:
        return CustomPageRoute(
          page: const ExamReports(),
          settings: settings,
        );
      case AppRoutes.calender:
        return CustomPageRoute(
          page: const CalenderView(),
          settings: settings,
        );
      case AppRoutes.fee:
        return CustomPageRoute(
          page: const FeeView(),
          settings: settings,
        );
      case AppRoutes.gallery:
        return CustomPageRoute(
          page: const GalleryView(),
          settings: settings,
        );
      case AppRoutes.communication:
        return CustomPageRoute(
          page: const CommunicationView(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
