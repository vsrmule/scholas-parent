import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../model/otp/otp_response.dart';
import '../model/student/student_response.dart';
import '../repo/student_repository.dart';

class StudentViewModel with ChangeNotifier {
  late BuildContext context;
  StudentResponse? _studentResponse;
  final StudentRepository _profileRepository = StudentRepository();
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters
  bool get getLoadingStatus => _isLoading;
  String get getErrorMessage => _errorMessage;
  StudentResponse? get studentResponse => _studentResponse;

  // Fetch profile details
  Future<void> getStudents(BuildContext context, String mobilenumber) async {

    try {
      _setLoading(true);
      _errorMessage = '';
      if (!context.mounted) return;


      StudentResponse response = await _profileRepository.getstudents(
        context,
        mobilenumber,
      );

      if (response.studentlist != null) {
        _studentResponse = response;
      } else {
        _errorMessage = 'Invalid student data received';
      }
    } catch (e) {
      _errorMessage = 'Failed to load profile: $e';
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
