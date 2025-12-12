import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:scholas/model/event/event_request.dart';
import 'package:scholas/model/event/event_response.dart';
import 'package:scholas/model/student/student_response.dart';
import 'package:scholas/repo/event_repository.dart';
import 'package:scholas/res/secure_storage.dart';
import 'package:table_calendar/table_calendar.dart';

class EventViewModel extends ChangeNotifier {
  final EventRepository _repository = EventRepository();
  final SecureStorage _secureStorage = SecureStorage();
  
  List<EventResponse> _allEvents = [];
  List<EventResponse> _currentMonthEvents = [];
  bool _isLoading = false;
  String? _errorMessage;
  
  // Calendar related properties
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  
  // Getters
  List<EventResponse> get allEvents => _allEvents;
  List<EventResponse> get currentMonthEvents => _currentMonthEvents;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime get focusedDay => _focusedDay;
  DateTime? get selectedDay => _selectedDay;
  CalendarFormat get calendarFormat => _calendarFormat;
  
  // Student selection
  List<StudentList> _studentsList = [];
  StudentList? _selectedStudent;
  
  List<StudentList> get studentsList => _studentsList;
  StudentList? get selectedStudent => _selectedStudent;
  
  // Initialize and fetch events
  Future<void> initialize() async {
    await getStudentList();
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
  
  // Fetch events from API
  Future<void> fetchEvents(int i) async {
    if (_selectedStudent == null) return;
    
    _setLoading(true);
    _errorMessage = null;
    
    try {

      
      final request = EventRequest(
        action: "READ",
        holidayId: 0,
        holidayName: "",
        holidayDate: "",
        schoolId: i,
      );
      
      final events = await _repository.getEvents(request);
      _allEvents = events;
      _updateCurrentMonthEvents();
      
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }
  
  // Update events for current month
  void _updateCurrentMonthEvents() {
    final year = _focusedDay.year;
    final month = _focusedDay.month;
    
    _currentMonthEvents = _allEvents.where((event) {
      if (event.holidayDate == null) return false;
      
      final date = DateTime.tryParse(event.holidayDate!);
      if (date == null) return false;
      
      return date.year == year && date.month == month;
    }).toList();
    
    notifyListeners();
  }
  
  // Calendar navigation methods
  void onPageChanged(DateTime focusedDay) {
    _focusedDay = focusedDay;
    _updateCurrentMonthEvents();
  }
  
  void onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    _selectedDay = selectedDay;
    _focusedDay = focusedDay;
    notifyListeners();
  }
  
  void setCalendarFormat(CalendarFormat format) {
    _calendarFormat = format;
    notifyListeners();
  }
  
  // Student selection methods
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
      await fetchEvents(student.schoolId ?? 0);
    }
    notifyListeners();
  }
  
  // Helper method to set loading state
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
  
  // Filter events by month and year
  List<EventResponse> filterEventsByMonth(int year, int month) {
    return _allEvents.where((event) {
      if (event.holidayDate == null) return false;
      
      final date = DateTime.tryParse(event.holidayDate!);
      if (date == null) return false;
      
      return date.year == year && date.month == month;
    }).toList();
  }
  
  // Check if a date has an event
  bool hasEventOn(DateTime date) {
    return _allEvents.any((event) {
      if (event.holidayDate == null) return false;
      
      final eventDate = DateTime.tryParse(event.holidayDate!);
      if (eventDate == null) return false;
      
      return eventDate.year == date.year && 
             eventDate.month == date.month && 
             eventDate.day == date.day;
    });
  }
}
