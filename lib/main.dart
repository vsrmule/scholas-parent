// main.dart (modified)
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:scholas/page_routing/app_routes.dart';
import 'package:scholas/page_routing/custom_route_generator.dart';
import 'package:scholas/utils/route_observer.dart';
import 'package:scholas/viewModel/attendance_view_model.dart';
import 'package:scholas/viewModel/communication_view_model.dart';
import 'package:scholas/viewModel/event_view_model.dart';
import 'package:scholas/viewModel/gallery_view_model.dart';
import 'package:scholas/viewModel/home_work_view_model.dart';
import 'package:scholas/viewModel/login_view_model.dart';
import 'package:scholas/viewModel/student_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Color(0xFF0461FE),
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // Keep main fast — don't do heavy awaits here.
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Create providers but keep constructors lightweight
        ChangeNotifierProvider(create: (_) => LoginViewModel()),
        ChangeNotifierProvider(create: (_) => StudentViewModel()),
        ChangeNotifierProvider(create: (_) => AttendanceViewModel()),
        ChangeNotifierProvider(create: (_) => HomeworkViewModel()),
        ChangeNotifierProvider(create: (_) => GalleryViewModel()),
        ChangeNotifierProvider(create: (_) => EventViewModel()),
        ChangeNotifierProvider(create: (_) => CommunicationViewModel()),
      ],
      child: MaterialApp(
        title: 'Scholas',
        navigatorObservers: [routeObserver],
        debugShowCheckedModeBanner: false,
        // start with SplashScreen, which will run initialization then navigate
        initialRoute: AppRoutes.splash, // add a splash route to your AppRoutes
        onGenerateRoute: CustomRouteGenerator.generateRoute,
        theme: ThemeData(
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: ZoomPageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            },
          ),
        ),
      ),
    );
  }
}
