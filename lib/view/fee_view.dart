import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:scholas/model/student/student_response.dart';
import 'package:scholas/viewModel/attendance_view_model.dart';

import '../res/secure_storage.dart';

class FeeView extends StatefulWidget {
  const FeeView({super.key});

  @override
  FeeState createState() => FeeState();
}

class FeeState extends State<FeeView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> examss = ["All Events","Current Month"];
  // Tab widths will be calculated dynamically based on text size
  late AttendanceViewModel dis;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: examss.length, vsync: this);
    _tabController.addListener(() {

    });

    // Initialize the view model
    dis = Provider.of<AttendanceViewModel>(context, listen: false);
    final SecureStorage secureStorage = SecureStorage();

    WidgetsBinding.instance.addPostFrameCallback((t) async {
      await dis.getStudentList();
      if (dis.studentsList.isNotEmpty) {
        final id = await secureStorage.readInt('selected_student_id');
        if (id != null && dis.studentsList.isNotEmpty) {
          final matchedStudent = dis.studentsList.firstWhere(
                (student) => student.studentId == id,
            orElse: () => dis.studentsList[0],
          );

          await dis.setSelectedStudentnoattendance(
              dis.studentsList.firstWhere((s) => s.studentId == matchedStudent.studentId)
          );

        } else {
          await dis.setSelectedStudentnoattendance(dis.studentsList[0]);
        }
      }
    });
  }


  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<AttendanceViewModel>(
        builder: (context, model, _) {
          return Column(
            children: [
              Stack(
                children: [
                  // Background SVG
                  SizedBox(
                    width: double.infinity,
                    height: 150,
                    child: SvgPicture.asset(
                      'assets/toolbarbg.svg',
                      fit: BoxFit.fill,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 40), // space for status bar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.arrow_back,
                                    color: Colors.white,
                                  ),
                                  onPressed: () => Navigator.pop(context),
                                ),
                                const Text(
                                  'Fee Payment',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            // Dummy dropdown (customize if needed)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                color: Colors.white,
                              ),
                              child: DropdownButton<StudentList>(
                                value: model.selectedStudent,
                                underline: const SizedBox(),
                                isDense: true,
                                items: model.studentsList.map((item) {
                                  return DropdownMenuItem<StudentList>(
                                    value: item,
                                    child: Text(
                                      "${item.studentFirstName} (${item.className.toString().replaceAll("Class", "")}-${item.sectionName})",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),),
                                  );
                                }).toList(),
                                onChanged: (val)
                                    {
                                      //model.setSelectedStudent(val),
                                    }

                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 5),
                      // TabBar
                    ],
                  ),
                ],
              ),

            ],
          );
        },
      ),
    );
  }
}
