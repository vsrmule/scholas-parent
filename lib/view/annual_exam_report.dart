import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholas/viewModel/attendance_view_model.dart';

import '../model/exam/exam_report_model.dart';

class AnnualExamReport extends StatefulWidget {
  const AnnualExamReport({super.key});

  @override
  AnnualExamReportState createState() => AnnualExamReportState();
}

class AnnualExamReportState extends State<AnnualExamReport> {
  @override
  void initState() {
    super.initState();
    final viewModel = Provider.of<AttendanceViewModel>(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (viewModel.selectedStudent != null) {
        viewModel.fetchExamReports(viewModel.selectedStudent!.studentId ?? 0);
        //viewModel.fetchAttendanceData(viewModel.selectedStudent!.studentId ?? 0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AttendanceViewModel>(
      builder: (context, viewModel, _) {
        if (viewModel.isLoadingExamReports) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (viewModel.examReportError != null) {
          return Center(
            child: Text(
              'Error: ${viewModel.examReportError}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        if (viewModel.examReportList.isEmpty) {
          return const Center(
            child: Text('No exam reports available'),
          );
        }

        // Filter out Cocurricular subjects
        final regularSubjects = viewModel.examReportList
            .where((report) => report.examName != "Cocurricular")
            .toList();

        // Group by subject name
        final subjectMap = <String, List<dynamic>>{};
        for (var report in regularSubjects) {
          if (report.subjectName != null) {
            if (!subjectMap.containsKey(report.subjectName)) {
              subjectMap[report.subjectName!] = [];
            }
            subjectMap[report.subjectName!]!.add(report);
          }
        }

        // Get cocurricular subjects
        final cocurricularSubjects = viewModel.examReportList
            .where((report) => report.examName == "Cocurricular")
            .toList();

        // Calculate total points and grades
        final allFinalGrades = <String>[];
        final totalFinalPoints = <int>[];

        return Container(
          color: Colors.grey.shade50,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats Card
              Card(
                elevation: 2,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      // _buildStatColumn('Attendance', viewModel.getAttendancePercentage()),
                      // _buildStatColumn('Working Days', viewModel.getWorkingDaysCount()),
                      // _buildStatColumn('Present Days', viewModel.getPresentDaysCount()),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Marks Table
              Card(
                elevation: 2,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Academic Performance',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          border: TableBorder.all(color: Colors.grey.shade300),
                          columnSpacing: 20,
                          headingRowColor: MaterialStateProperty.all(
                            Colors.lightBlue.shade50,
                          ),
                          headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                          dataRowColor: MaterialStateProperty.resolveWith<Color>(
                            (Set<MaterialState> states) {
                              if (states.contains(MaterialState.selected)) {
                                return Colors.grey.shade100;
                              }
                              return Colors.white;
                            },
                          ),
                          dataTextStyle: const TextStyle(fontSize: 14),
                          horizontalMargin: 12,
                          dividerThickness: 1,
                          columns: const [
                            DataColumn(
                              label: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: Text(
                                  'Subject',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: Text(
                                  '4FA\'s',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: Text(
                                  'SA-1',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: Text(
                                  'SA-2',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: Text(
                                  'Final Grade',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: Text(
                                  'Grade Points',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                          rows: subjectMap.entries.map((entry) {
                            final subject = entry.key;
                            final exams = entry.value;

                            // Get grades for different exam types
                            final List<String?> faGrades = exams
                                .where((e) => e.examName != null && e.examName!.startsWith("FA"))
                                .map<String?>((e) => e.gradeName)
                                .toList();


                            final sa1Grade = exams
                                .firstWhere(
                                  (e) => e.examName == "SA-1",
                                  orElse: () => null,
                                )
                                ?.gradeName ?? "E";

                            final sa2Grade = exams
                                .firstWhere(
                                  (e) => e.examName == "SA-2",
                                  orElse: () => null,
                                )
                                ?.gradeName ?? "E";

                            // Calculate best FA grade
                            final faBest = GradeUtils.getBestGrade(faGrades);

                            // Calculate final grade
                            final finalGrade = GradeUtils.calculateFinalGrade(
                              faBest,
                              sa1Grade,
                              sa2Grade,
                            );

                            // Get grade points
                            final finalPoints = GradeUtils.getGradePoint(finalGrade);

                            // Add to totals for overall calculation
                            allFinalGrades.add(finalGrade);
                            totalFinalPoints.add(finalPoints);

                            return DataRow(
                              color: MaterialStateProperty.resolveWith<Color>(
                                (Set<MaterialState> states) {
                                  // Alternate row colors for Excel-like appearance
                                  return subjectMap.keys.toList().indexOf(subject) % 2 == 0
                                      ? Colors.white
                                      : Colors.grey.shade50;
                                },
                              ),
                              cells: [
                                DataCell(Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(subject, style: const TextStyle(fontWeight: FontWeight.w500)),
                                )),
                                DataCell(Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(faBest),
                                )),
                                DataCell(Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(sa1Grade),
                                )),
                                DataCell(Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(sa2Grade),
                                )),
                                DataCell(Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(finalGrade, style: const TextStyle(fontWeight: FontWeight.bold)),
                                )),
                                DataCell(Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(finalPoints.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                                )),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Overall Performance Card
              Card(
                elevation: 2,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Overall Performance',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        child: DataTable(
                          border: TableBorder.all(color: Colors.grey.shade300),
                          columnSpacing: 20,
                          headingRowColor: MaterialStateProperty.all(
                            Colors.lightBlue.shade50,
                          ),
                          headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                          dataRowColor: MaterialStateProperty.all(Colors.white),
                          dataTextStyle: const TextStyle(fontSize: 14),
                          horizontalMargin: 12,
                          dividerThickness: 1,
                          columns: const [
                            DataColumn(
                              label: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: Text(
                                  'Points',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: Text(
                                  'Grade',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: Text(
                                  'Percentage',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                          rows: [
                            DataRow(
                              cells: [
                                DataCell(Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    _calculateAveragePoints(totalFinalPoints, subjectMap.length),
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                )),
                                DataCell(Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    GradeUtilsGrade.getBestGrade(
                                      int.parse(_calculateAveragePoints(totalFinalPoints, subjectMap.length)),
                                    ),
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                )),
                                DataCell(Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    _calculatePercentage(totalFinalPoints, subjectMap.length),
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                )),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Co-curricular Table
              if (cocurricularSubjects.isNotEmpty)
                Card(
                  elevation: 2,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Co-Curricular Activities',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        DataTable(
                          border: TableBorder.all(color: Colors.grey.shade300),
                          columnSpacing: 20,
                          headingRowColor: MaterialStateProperty.all(
                            Colors.lightBlue.shade50,
                          ),
                          headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                          dataRowColor: MaterialStateProperty.resolveWith<Color>(
                            (Set<MaterialState> states) {
                              if (states.contains(MaterialState.selected)) {
                                return Colors.grey.shade100;
                              }
                              return Colors.white;
                            },
                          ),
                          dataTextStyle: const TextStyle(fontSize: 14),
                          horizontalMargin: 12,
                          dividerThickness: 1,
                          columns: const [
                            DataColumn(
                              label: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: Text(
                                  'Subject',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: Text(
                                  'Grade',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                          rows: cocurricularSubjects.asMap().entries.map((entry) {
                            final index = entry.key;
                            final subject = entry.value;
                            return DataRow(
                              color: MaterialStateProperty.resolveWith<Color>(
                                (Set<MaterialState> states) {
                                  // Alternate row colors for Excel-like appearance
                                  return index % 2 == 0 ? Colors.white : Colors.grey.shade50;
                                },
                              ),
                              cells: [
                                DataCell(Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(subject.subjectName ?? "", style: const TextStyle(fontWeight: FontWeight.w500)),
                                )),
                                DataCell(Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(subject.gradeName ?? ""),
                                )),
                              ],
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ));
      }
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: label == 'Attendance' ? Colors.blue.shade700 : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  String _calculateAveragePoints(List<int> points, int subjectCount) {
    if (points.isEmpty || subjectCount == 0) return "0";
    final sum = points.fold(0, (a, b) => a + b);
    return (sum / subjectCount).round().toString();
  }

  String _calculatePercentage(List<int> points, int subjectCount) {
    if (points.isEmpty || subjectCount == 0) return "0%";
    final sum = points.fold(0, (a, b) => a + b);
    final maxPossible = subjectCount * 10; // Maximum possible points (A1 = 10 points)
    final percentage = ((sum / maxPossible) * 100).round();
    return "$percentage%";
  }
}
