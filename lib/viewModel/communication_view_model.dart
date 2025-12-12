import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart';
import 'package:scholas/model/communication/communication_response.dart';
import 'package:scholas/model/student/student_response.dart';
import 'package:scholas/repo/communication_repository.dart';
import 'package:scholas/repo/student_repository.dart';
import 'package:scholas/res/secure_storage.dart';

class CommunicationViewModel extends ChangeNotifier {
  final CommunicationRepository _repository = CommunicationRepository();
  final StudentRepository _studentRepository = StudentRepository();
  final SecureStorage _secureStorage = SecureStorage();


  // Communication data
  List<CommunicationResponse> _communicationList = [];
  List<CommunicationResponse> get communicationList => _communicationList;

  // Class teacher data
  CommunicationResponse? _classTeacher;
  CommunicationResponse? get classTeacher => _classTeacher;

  // Student list and selected student
  List<StudentList> _studentsList = [];
  List<StudentList> get studentsList => _studentsList;

  StudentList? _selectedStudent;
  StudentList? get selectedStudent => _selectedStudent;

  // Loading state
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Error state
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Initialize data
  Future<void> initData() async {
    await getStudentList(); await getStudentList();
    if (_studentsList.isNotEmpty) {
      final id = await _secureStorage.readInt('selected_student_id');
      if (id != null) {
        final matchedStudent = _studentsList.firstWhere(
              (student) => student.studentId == id,
          orElse: () => _studentsList[0],
        );
        await setSelectedStudent(matchedStudent);
      } else {
        await setSelectedStudent(_studentsList[0]);
      }
    }
  }

  // Get student list
  Future<void> getStudentList() async {
    _studentsList.clear();
    final String? storedData = await _secureStorage.readValue('student_list');
    if (storedData == null) return;

    final List<dynamic> decodedData = jsonDecode(storedData);
    _studentsList.addAll(
      decodedData.map((json) => StudentList.fromJson(json)).toList(),
    );
    notifyListeners();
  }

  Future<void> setSelectedStudent(StudentList? student) async {
    _selectedStudent = student;
    if (student != null) {
      await _secureStorage.writeInt('selected_student_id', student.studentId ?? 0);
      await fetchCommunicationData(student.schoolId ?? 0);
    }
    notifyListeners();
  }

  // Fetch communication data
  Future<void> fetchCommunicationData(int i) async {
    if (_selectedStudent == null) return;
    
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final studentId = _selectedStudent!.studentId.toString();
      final communicationData = await _repository.getCommunication(studentId);
      
      _communicationList = communicationData;
      
      // Find class teacher
      _classTeacher = _communicationList.firstWhere(
        (teacher) => teacher.isClassTeacher == "Yes",
        orElse: () => CommunicationResponse(),
      );
      
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  // Helper to update loading state
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
