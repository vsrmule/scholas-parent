import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholas/model/exam/exam_report_model.dart';
import 'package:scholas/model/exam/exam_report_new_model.dart';
import 'package:scholas/viewModel/attendance_view_model.dart';
import 'package:scholas/repo/student_repository.dart';

class TermExamReport extends StatefulWidget {
  final String examTerm;

  const TermExamReport({
    super.key,
    required this.examTerm,
  });

  @override
  TermExamReportState createState() => TermExamReportState();
}

class TermExamReportState extends State<TermExamReport> {
  List<Subject> filteredSubjects = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    final viewModel = Provider.of<AttendanceViewModel>(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (viewModel.selectedStudent != null) {
        _fetchExamReports(viewModel.selectedStudent!.studentId ?? 0);
      }
    });
  }

  Future<void> _fetchExamReports(int studentId) async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      // Call the API to get exam reports
      final viewModel = Provider.of<AttendanceViewModel>(context, listen: false);
      await viewModel.fetchExamReportsNew(studentId);

      // Process the response to filter subjects by exam term
      _filterSubjectsByExamTerm(viewModel);

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  void _filterSubjectsByExamTerm(AttendanceViewModel viewModel) {
    // Get filtered subjects from the view model
    final subjects = viewModel.getSubjectsByExamName(widget.examTerm);

    setState(() {
      filteredSubjects = subjects;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Text(
          'Error: $errorMessage',
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    if (filteredSubjects.isEmpty) {
      return Center(
        child: Text(
          'No reports available for ${widget.examTerm}',
          style: const TextStyle(fontSize: 16),
        ),
      );
    }

    return Container(
      color: Colors.white,
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: filteredSubjects.length,
        itemBuilder: (context, index) {
          final subject = filteredSubjects[index];
          return _buildSubjectCard(subject);
        },
      ),
    );
  }

  Widget _buildSubjectCard(Subject subject) {
    final bool isPassing = (subject.marks ?? 0) >= 35; // Assuming 35 is passing mark
    final int gradePoint = _getGradePoint(subject.gradeName ?? "E");

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject.subjectName ?? 'Unknown Subject',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    // Marks column
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Marks',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          Text(
                            '${subject.marks?.toStringAsFixed(0) ?? "N/A"}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Grade column
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Grade',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          Text(
                            subject.gradeName ?? 'N/A',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Grade Points column
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Grade Points',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          Text(
                            '$gradePoint',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Pass/Fail status
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isPassing ? const Color(0x4500FF44) : Colors.red.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              isPassing ? 'Pass' : 'Fail',
                              style: TextStyle(
                                fontSize: 12,
                                color: isPassing ? Colors.green.shade800 : Colors.red.shade800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: () {
                              // Show remarks dialog
                              _showRemarksDialog(subject);
                            },
                            child: const Text(
                              'Remarks',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Divider(
              height: 1,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  void _showRemarksDialog(Subject subject) {
    final subjectName = subject.subjectName ?? 'this subject';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remarks for $subjectName'),
        content: Text(
          'Student has ${(subject.marks ?? 0) >= 35 ? 'passed' : 'failed'} in $subjectName with ${subject.marks?.toStringAsFixed(0) ?? "N/A"} marks and grade ${subject.gradeName ?? "N/A"}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // Helper method to get grade points from grade name
  int _getGradePoint(String gradeName) {
    final Map<String, int> gradePoints = {
      'A1': 10,
      'A2': 9,
      'B1': 8,
      'B2': 7,
      'C1': 6,
      'C2': 5,
      'D1': 4,
      'D2': 3,
      'E': 2,
    };
    return gradePoints[gradeName] ?? 0;
  }


}
