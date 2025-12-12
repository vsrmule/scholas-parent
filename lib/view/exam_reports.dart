import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:scholas/model/student/student_response.dart';
import 'package:scholas/view/annual_exam_report.dart';
import 'package:scholas/view/term_exam_report.dart';
import 'package:scholas/viewModel/attendance_view_model.dart';

import '../res/secure_storage.dart';

class ExamReports extends StatefulWidget {
  const ExamReports({super.key});

  @override
  ExamReportsState createState() => ExamReportsState();
}

class ExamReportsState extends State<ExamReports>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> examss = ["ANNUAL","FA1", "FA2", "SA1", "FA3","FA4","SA2"];
  // Tab widths will be calculated dynamically based on text size
  late AttendanceViewModel dis;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: examss.length, vsync: this);
    _tabController.addListener(() {
      // You can add tab change listener logic here if needed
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

          // Fetch exam reports for the selected student
          await dis.fetchExamReports(matchedStudent.studentId ?? 0);
         // await dis.fetchAttendanceData(matchedStudent.studentId ?? 0);

        } else {
          await dis.setSelectedStudentnoattendance(dis.studentsList[0]);

          // Fetch exam reports for the first student
          await dis.fetchExamReports(dis.studentsList[0].studentId ?? 0);
        //  await dis.fetchAttendanceData(dis.studentsList[0].studentId ?? 0);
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
                                  'Exam Reports',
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
                                onChanged: (val) {
                                //  model.setSelectedStudent(val);
                                  if (val != null) {
                                    model.fetchExamReports(val.studentId ?? 0);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 5),
                      // TabBar
                      TabBar(
                        controller: _tabController,
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.white,
                        indicator: UnderlineTabIndicator(
                          borderSide: BorderSide(color: Colors.white, width: 3),
                        ),
                        indicatorSize: TabBarIndicatorSize.tab,
                        tabs:
                            examss.map((exams) {
                              return Container(
                                // Width based on content instead of fixed width
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 5.0),
                                  child: Text(
                                    exams.toUpperCase(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                        physics: BouncingScrollPhysics(),
                        dividerColor: Colors.transparent,

                        // labelPadding: EdgeInsets.symmetric(
                        //   horizontal: 16, // Increased horizontal padding for better spacing
                        //   vertical: 2,
                        // ),
                      ),
                    ],
                  ),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: examss.map((exams) {
                    if (exams == "ANNUAL") {
                      return const AnnualExamReport();
                    } else if (exams == "FA1") {
                      return const TermExamReport(examTerm: "FA-1");
                    } else if (exams == "FA2") {
                      return const TermExamReport(examTerm: "FA-2");
                    } else if (exams == "SA1") {
                      return const TermExamReport(examTerm: "SA-1");
                    } else if (exams == "FA3") {
                      return const TermExamReport(examTerm: "FA-3");
                    } else if (exams == "FA4") {
                      return const TermExamReport(examTerm: "FA-4");
                    } else if (exams == "SA2") {
                      return const TermExamReport(examTerm: "SA-2");
                    } else {
                      // For other tabs, show placeholder or implement specific views
                      return Center(
                        child: Text(
                          '$exams - Coming Soon',
                          style: const TextStyle(fontSize: 18),
                        ),
                      );
                    }
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
