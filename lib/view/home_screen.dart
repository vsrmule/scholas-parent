import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:scholas/model/login/login_response.dart';
import 'package:scholas/model/otp/otp_response.dart';
import 'package:scholas/model/student/student_response.dart';
import 'package:scholas/page_routing/app_routes.dart';
import 'package:scholas/utils/animation_utils.dart';
import 'package:scholas/view/attendance_view.dart';
import 'package:scholas/view/home_work.dart';
import 'package:scholas/viewModel/student_view_model.dart';
import '../data/api_urls.dart';
import '../res/secure_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../utils/route_observer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware{
  int selectedIndex = 0;
  final SecureStorage _secureStorage = SecureStorage();
  List<StudentList> students = [];
  final storage = FlutterSecureStorage();
  OtpResponse? otpresponse;

  @override
  void initState() {
    super.initState();
    _retrieveLoginResponse();

  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // subscribe this state to the global routeObserver
    final ModalRoute? route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
  }


  @override
  void dispose() {
    // unsubscribe when widget is removed
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  // Called when a pushed route is popped and this route shows up again.
  @override
  void didPopNext() {
    super.didPopNext();
    // Called when user navigates back to this page (pop from next route)
    _loadSelectedIndex();

    // call any other methods you need here
    // someOtherMethod();
  }


  Future<void> _retrieveLoginResponse() async {
    // Read the value from secure storage
    final response = await storage.read(key: 'loginResponse');

    if (response != null && response.isNotEmpty) {
      try {
        // Decode the response string into a JSON object and convert to LoginResponse
        otpresponse = OtpResponse.fromJson(jsonDecode(response));

        WidgetsBinding.instance.addPostFrameCallback((_) async {
          final provider = Provider.of<StudentViewModel>(context, listen: false);
          await provider.getStudents(context,otpresponse?.phonenumber ?? "");
          final fetchedStudents = provider.studentResponse?.studentlist ?? [];

          if (mounted) {
            setState(() {
              students = fetchedStudents;
            });
            final String encodedData = jsonEncode(
              students.map((e) => e.toJson()).toList(),
            );
            await _secureStorage.writeValue('student_list', encodedData);
            await _loadSelectedIndex(); // load only after students are fetched
          }
        });
      } catch (e) {
        debugPrint('Error decoding loginResponse: $e');
        otpresponse = null;
      }
    } else {
      otpresponse = null;
    }
  }

  Future<void> _loadSelectedIndex() async {
    int? savedIndex = await _secureStorage.readInt('selected_student_index');
    if (savedIndex != null && savedIndex < students.length) {
      String selectedStudentId = students[savedIndex].studentId.toString();
      debugPrint("Selected Student ID: $selectedStudentId");

      await _secureStorage.writeInt(
        'selected_student_id',
        students[savedIndex].studentId ?? 0,
      );
      setState(() {
        selectedIndex = savedIndex;
      });
    } else if (savedIndex == null && students.isNotEmpty) {
      _onStudentTap(0);
    }
  }

  Future<void> _onStudentTap(int index) async {
    setState(() {
      selectedIndex = index;
    });
    await _secureStorage.writeInt('selected_student_index', index);

    String selectedStudentId = students[index].studentId.toString();
    await _secureStorage.writeInt(
      'selected_student_id',
      students[index].studentId ?? 0,
    );

    debugPrint("Selected Student ID: $selectedStudentId");
  }

  final List<Map<String, dynamic>> dashboardItems = [
    {"icon": "assets/icons/homework.png", "title": "Home Work"},
    {"icon": "assets/icons/attendance.png", "title": "Attendance"},
    {"icon": "assets/icons/fee.png", "title": "Fees"},
    {"icon": "assets/icons/exam.png", "title": "Exam Reports"},
    {"icon": "assets/icons/timetable.png", "title": "Time Table"},
    {"icon": "assets/icons/communication.png", "title": "Communication"},
    {"icon": "assets/icons/calender.png", "title": "Calendar"},
    {"icon": "assets/icons/gallery.png", "title": "Gallery"},
  ];

  @override
  Widget build(BuildContext context) {
    final List<Color> colorOptions = [
      const Color(0xFFFFBDBD), // soft red
      const Color(0xFF99FFCC), // soft green
      const Color(0xFFCCE5FF), // soft blue
      const Color(0xFFFFE0B2), // soft orange
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Toolbar background SVG
          SizedBox(
            width: double.infinity,
            height: 140,
            child: SvgPicture.asset('assets/toolbarbg.svg', fit: BoxFit.cover),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: MediaQuery.of(context).size.height * 0.04),
              // Header content (placed below the SVG; no overlay)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: otpresponse == null
                    ? const Center(child: CircularProgressIndicator())
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: Colors.white,
                                backgroundImage: NetworkImage(
                                  ApiConstants.imageurl +
                                      (otpresponse?.logo ?? "")
                                          .toString(),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  (otpresponse?.schoolName ??
                                          "School")
                                      .toString(),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Hello ${otpresponse?.userName ?? "User"}",
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),

              // Student horizontal chips (no overlay — placed in normal flow)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  height: 60, // chip area height; adjust as needed
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: students.length,
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.zero,
                    primary: false,
                    // important: allow nested scrolling
                    itemBuilder: (context, index) {
                      final student = students[index];
                      final isSelected = selectedIndex == index;

                      return GestureDetector(
                        onTap: () => _onStudentTap(index),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF226EEC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.grey[300]!
                                  : const Color(0xFF0461FE),
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: Colors.blue.withOpacity(0.3),
                                      blurRadius: 6,
                                    ),
                                  ]
                                : [],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 60,
                                child: Text(
                                  student.studentFirstName ?? '',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      colorOptions[index % colorOptions.length],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  "${student.className ?? ''}-${student.sectionName ?? ''}",
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),

                      Align(
                        alignment: Alignment.topLeft,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            "Dashboard",
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: AnimationLimiter(
                          child: GridView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 1.4,
                                ),
                            itemCount: dashboardItems.length,
                            itemBuilder: (context, index) {
                              return AnimationConfiguration.staggeredGrid(
                                position: index,
                                duration: const Duration(milliseconds: 500),
                                columnCount: 3,
                                child: ScaleAnimation(
                                  scale: 0.9,
                                  child: FadeInAnimation(
                                    child: GestureDetector(
                                      onTap: () {
                                        if (index == 0) {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  const HomeWorkScreen(),
                                            ),
                                          );
                                        } else if (index == 1) {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  const AttendancePage(),
                                            ),
                                          );
                                        } else if (index == 2) {
                                          Navigator.pushNamed(
                                            context,
                                            AppRoutes.fee,
                                          );
                                        } else if (index == 3) {
                                          Navigator.pushNamed(
                                            context,
                                            AppRoutes.examReports,
                                          );
                                        } else if (index == 4) {
                                          Navigator.pushNamed(
                                            context,
                                            AppRoutes.timetable,
                                          );
                                        } else if (index == 5) {
                                          Navigator.pushNamed(
                                            context,
                                            AppRoutes.communication,
                                          );
                                        } else if (index == 6) {
                                          Navigator.pushNamed(
                                            context,
                                            AppRoutes.calender,
                                          );
                                        } else if (index == 7) {
                                          Navigator.pushNamed(
                                            context,
                                            AppRoutes.gallery,
                                          );
                                        }
                                      },
                                      child: AnimationUtils.pulse(
                                        Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            border: Border.all(
                                              color: Colors.grey.shade100,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.grey.withOpacity(
                                                  0.2,
                                                ),
                                                blurRadius: 5,
                                              ),
                                            ],
                                          ),
                                          child: Stack(
                                            children: [
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                child: Image.asset(
                                                  'assets/mask_group.png',
                                                  fit: BoxFit.cover,
                                                  width: double.infinity,
                                                  height: 45,
                                                ),
                                              ),
                                              Center(
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Container(
                                                      width: 35,
                                                      height: 35,
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        shape: BoxShape.circle,
                                                        border: Border.all(
                                                          color: Colors
                                                              .grey
                                                              .shade300,
                                                          width: 1,
                                                        ),
                                                      ),
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets.all(
                                                              8.0,
                                                            ),
                                                        child: Image.asset(
                                                          dashboardItems[index]["icon"],
                                                          fit: BoxFit.fill,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 5),
                                                    Text(
                                                      dashboardItems[index]["title"],
                                                      style: const TextStyle(
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.black,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.topLeft,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            "Overall Report",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              blurRadius: 5,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              'assets/image_3.png',
                              width: 60,
                              height: 60,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  _buildMetric("Attendance", "34.6%", Colors.blue),
                                  _verticalDivider(),
                                  _buildMetric(
                                    "Grtade",
                                    "-",
                                    Colors.green,
                                  ),
                                  _verticalDivider(),
                                  _buildMetric(
                                    "Points",
                                    "-",
                                    Colors.green,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetric(String title, String value, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle( fontSize: 12,color: color, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(width: 1, height: 30, color: Colors.grey.shade300);
  }
}
