import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:scholas/model/gallery/gallery_response.dart';
import 'package:scholas/model/student/student_response.dart';
import 'package:scholas/repo/gallery_repository.dart';
import 'package:scholas/res/secure_storage.dart';

class GalleryViewModel extends ChangeNotifier {
  // Gallery data for each folder
  Map<String, GalleryResponse?> _galleryResponses = {};
  Map<String, GalleryResponse?> get galleryResponses => _galleryResponses;

  // Folders to display
  final List<String> folders = ['events', 'class', 'notifications'];

  // Loading state
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Error state
  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  // Selected folder/category
  String _selectedFolder = 'events';
  String get selectedFolder => _selectedFolder;

  // Student list and selected student
  List<StudentList> _studentsList = [];
  List<StudentList> get studentsList => _studentsList;

  StudentList? _selectedStudent;
  StudentList? get selectedStudent => _selectedStudent;

  // Tab controller
  int _selectedTabIndex = 0;
  int get selectedTabIndex => _selectedTabIndex;

  // Initialize with student list
  Future<void> getStudentList() async {
    _studentsList.clear();
    final SecureStorage secureStorage = SecureStorage();
    final String? storedData = await secureStorage.readValue('student_list');
    if (storedData == null) return;

    final List<dynamic> decodedData = jsonDecode(storedData);
    _studentsList.addAll(
      decodedData.map((json) => StudentList.fromJson(json)).toList(),
    );
    notifyListeners();
  }

  // Set selected student
  Future<void> setSelectedStudent(StudentList? student) async {
    _selectedStudent = student;
    if (student != null) {
      final SecureStorage secureStorage = SecureStorage();
      await secureStorage.writeInt('selected_student_id', student.studentId ?? 0);
      await getGallery();
    }
    notifyListeners();
  }

  // Set selected student without fetching gallery
  Future<void> setSelectedStudentWithoutFetch(StudentList? student) async {
    _selectedStudent = student;
    if (student != null) {
      final SecureStorage secureStorage = SecureStorage();
      await secureStorage.writeInt('selected_student_id', student.studentId ?? 0);
    }
    notifyListeners();
  }

  // Set selected folder
  void setSelectedFolder(String folder) {
    _selectedFolder = folder;
    getGallery();
  }

  // Set selected tab index
  void setSelectedTabIndex(int index) {
    _selectedTabIndex = index;
    notifyListeners();
  }

  // Get gallery data for a specific folder
  Future<void> getGallery() async {
    if (_selectedStudent == null) return;

    try {
      _setLoading(true);
      _errorMessage = '';

      final response = await GalleryRepository().getGallery(
        _selectedStudent?.schoolId.toString() ?? '',
        _selectedFolder,
      );

      _galleryResponses[_selectedFolder] = response;
      _setLoading(false);
    } catch (e) {
      _errorMessage = 'Failed to load gallery: $e';
      _setLoading(false);
    }
  }

  // Load all folders
  Future<void> loadAllFolders() async {
    if (_selectedStudent == null) return;

    try {
      _setLoading(true);
      _errorMessage = '';

      for (String folder in folders) {
        try {
          final response = await GalleryRepository().getGallery(
            _selectedStudent?.schoolId.toString() ?? '',
            folder,
          );
          _galleryResponses[folder] = response;
        } catch (e) {
          debugPrint('Error loading folder $folder: $e');
          _galleryResponses[folder] = null;
        }
      }

      _setLoading(false);
    } catch (e) {
      _errorMessage = 'Failed to load galleries: $e';
      _setLoading(false);
    }
  }

  // Helper to update loading state
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
