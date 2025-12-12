import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:scholas/model/home_work_response_model.dart';
import 'package:scholas/model/student/student_response.dart';
import 'package:scholas/repo/student_repository.dart';
import 'package:scholas/res/secure_storage.dart';
import 'package:table_calendar/table_calendar.dart';

class HomeworkViewModel extends ChangeNotifier {
  DateTime focusedDay = DateTime.now();
  DateTime? selectedDay = DateTime.now();
  CalendarFormat calendarFormat = CalendarFormat.week;

  List<HomeWorkResponse> _homeworks = [];
  List<HomeWorkResponse> get homeworks => _homeworks;

  final List<String> monthNames = List.generate(
    12,
    (index) => DateFormat.MMMM().format(DateTime(0, index + 1)),
  );

  DateTime get getFocusedDay => focusedDay;
  DateTime? get getSelectedDay => selectedDay;

  bool loaderStatus = false; // Track loader status
  bool get getLoaderStatus => loaderStatus;

  void changeMonth(String month) {
    int selectedMonth = monthNames.indexOf(month) + 1;
    focusedDay = DateTime(focusedDay.year, selectedMonth, 1);
    notifyListeners();
  }

  void selectDay(DateTime selectedDate, DateTime focusedDate) {
    selectedDay = selectedDate;
    focusedDay = focusedDate;
    loadHomeworks();
    notifyListeners();
  }

  // Set loaderStatus to true before starting the future
  // Set loaderStatus to false after the future completes
  loadHomeworks() async {
    loaderStatus = true; // Show loader before function
    notifyListeners();

    try {
      if (selectedStudent == null) return;
      String formattedDate = DateFormat(
        'yyyy-MM-dd',
      ).format(selectedDay ?? focusedDay);
      final data = await StudentRepository().getStudentHomeworkById(
        '${selectedStudent?.studentId}',
        formattedDate,
      );
      _homeworks = data;
      loaderStatus = false; // Hide loader after function completes
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching homework: $e');
      loaderStatus = false; // Hide loader on error
      notifyListeners();
    }
  }

  List<StudentList> studentsList = [];
  StudentList? selectedStudent;

  Future<void> getStudentList() async {
    loaderStatus = true; // Show loader before function
    notifyListeners();

    studentsList.clear();
    final SecureStorage secureStorage = SecureStorage();
    final String? storedData = await secureStorage.readValue('student_list');
    if (storedData == null) {
      loaderStatus = false; // Hide loader if no data found
      notifyListeners();
      return;
    }

    final List<dynamic> decodedData = jsonDecode(storedData);
    studentsList.addAll(
      decodedData.map((json) => StudentList.fromJson(json)).toList(),
    );

    if (studentsList.isNotEmpty) {
      final id = await secureStorage.readInt('selected_student_id');
      if (id != null) {
        final matchedStudent = studentsList.firstWhere(
          (student) => student.studentId == id,
          orElse: () => studentsList[0],
        );
        await setSelectedStudent(matchedStudent);
      }
    }
    loaderStatus = false; // Hide loader after function completes
    notifyListeners();
  }

  Future<void> setSelectedStudent(StudentList student) async {
    loaderStatus = true; // Show loader before function
    notifyListeners();

    selectedStudent = student;
    await loadHomeworks();
    loaderStatus = false; // Hide loader after function completes
    notifyListeners();
  }

  setMonth(String monthName) {
    final monthIndex = monthNames.indexOf(monthName) + 1;
    focusedDay = DateTime(focusedDay.year, monthIndex, 1);
    notifyListeners();
  }

  changePage(DateTime newFocusedDay) {
    // Only update the focused day for the calendar display
    // without changing the selected day
    focusedDay = newFocusedDay;

    // Don't automatically select a new date when scrolling
    // The user needs to explicitly select a date

    notifyListeners();
  }
}
