import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:scholas/model/exam/exam_report_model.dart';
import 'package:scholas/model/exam/exam_report_new_model.dart';
import 'package:scholas/repo/student_repository.dart';
import '../model/attendance_response_model.dart';
import '../model/student/student_response.dart';
import '../res/secure_storage.dart';
class AttendanceViewModel extends ChangeNotifier {
  // Old structure (kept for backward compatibility if needed)
  List<AttendanceModel> _attendanceList = [];

  // New structure from API
  AttendanceModel? _attendanceModel;
  bool _isLoadingAttendance = false;
  String? _attendanceError;

  List<ExamReportModel> _examReportList = [];
  ExamReportNewModel? _examReportNewModel;
  bool _isLoadingExamReports = false;
  String? _examReportError;

  // Getters
  List<AttendanceModel> get attendanceList => _attendanceList;
  AttendanceModel? get attendanceModel => _attendanceModel;
  bool get isLoadingAttendance => _isLoadingAttendance;
  String? get attendanceError => _attendanceError;

  List<ExamReportModel> get examReportList => _examReportList;
  ExamReportNewModel? get examReportNewModel => _examReportNewModel;
  bool get isLoadingExamReports => _isLoadingExamReports;
  String? get examReportError => _examReportError;


  Future<void> fetchAttendanceData(int studentId, int monthNameToNumber) async {
    try {

      //to clear previous data if any
      _attendanceList.clear();
      _attendanceModel = null;


      _isLoadingAttendance = true;
      _attendanceError = null;
      notifyListeners();

      // Now returns single AttendanceModel instead of List
      final response = await StudentRepository().getStudentAttendancebyId(
          '$studentId', monthNameToNumber
      );

      // Store the complete response model
      _attendanceModel = response[0];

      // Clear old list since we're using new structure
      _attendanceList = response;
      _isLoadingAttendance = false;
      notifyListeners();
    } catch (e) {
      _attendanceError = e.toString();
      _isLoadingAttendance = false;
      debugPrint('Error fetching attendance: $e');
      notifyListeners();
    }
  }

  List<StudentList> studentsList = [];

  getStudentList() async {
    studentsList.clear();
    final SecureStorage secureStorage = SecureStorage();
    final String? storedData = await secureStorage.readValue('student_list');
    if (storedData == null) return [];

    final List<dynamic> decodedData = jsonDecode(storedData);
    studentsList.addAll(
      decodedData.map((json) => StudentList.fromJson(json)).toList(),
    );
    notifyListeners();
  }

  StudentList? selectedStudent;

  setSelectedStudent(StudentList? student, int monthNameToNumber) {
    selectedStudent = student;
    fetchAttendanceData(selectedStudent?.studentId ?? 0, monthNameToNumber);
    notifyListeners();
  }

  setSelectedStudentnoattendance(StudentList? student) {
    selectedStudent = student;
    notifyListeners();
  }

  // Exam Report Methods
  Future<void> fetchExamReports(int studentId) async {
    try {
      _isLoadingExamReports = true;
      _examReportError = null;
      notifyListeners();

      final response = await StudentRepository().getStudentExamReportsById(
        '$studentId',
      );
      _examReportList = response;
      _isLoadingExamReports = false;
      notifyListeners();
    } catch (e) {
      _examReportError = e.toString();
      _isLoadingExamReports = false;
      debugPrint('Error fetching exam reports: $e');
      notifyListeners();
    }
  }

  // Fetch new exam report model
  Future<void> fetchExamReportsNew(int studentId) async {
    try {
      _isLoadingExamReports = true;
      _examReportError = null;
      notifyListeners();

      final response = await StudentRepository().getStudentExamReportsNewById(
        '$studentId',
      );
      _examReportNewModel = response;
      _isLoadingExamReports = false;
      notifyListeners();
    } catch (e) {
      _examReportError = e.toString();
      _isLoadingExamReports = false;
      debugPrint('Error fetching new exam reports: $e');
      notifyListeners();
    }
  }

  // Get exam reports filtered by exam name
  List<ExamReportModel> getExamReportsByName(String examName) {
    return _examReportList.where((report) => report.examName == examName).toList();
  }

  // Get filtered subjects by exam name from new model
  List<Subject> getSubjectsByExamName(String examName) {
    if (_examReportNewModel == null || _examReportNewModel!.examReports == null) {
      return [];
    }

    final examReports = _examReportNewModel!.examReports!;
    final List<Subject> filteredSubjects = [];

    void addFilteredSubjects(List<Subject> subjects) {
      filteredSubjects.addAll(
          subjects.where((subject) => subject.examName == examName)
      );
    }

    addFilteredSubjects(examReports.stlanguage);
    addFilteredSubjects(examReports.ndlanguage);
    addFilteredSubjects(examReports.English);
    addFilteredSubjects(examReports.Mathematics);
    addFilteredSubjects(examReports.Science);
    addFilteredSubjects(examReports.Socialstudies);
    addFilteredSubjects(examReports.Computer);
    addFilteredSubjects(examReports.gk);
    addFilteredSubjects(examReports.ValueEduandlifeskills);
    addFilteredSubjects(examReports.Artsandcultureeducation);
    addFilteredSubjects(examReports.Healthandphysicaleducation);
    addFilteredSubjects(examReports.Workandcomputereducation);

    return filteredSubjects;
  }



}