import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:scholas/model/attendance_response_model.dart';
import 'package:scholas/model/student/student_response.dart';
import 'package:scholas/res/leave_request_dialog.dart';
import 'package:scholas/res/secure_storage.dart';
import 'package:table_calendar/table_calendar.dart';

import '../viewModel/attendance_view_model.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  AttendancePageState createState() => AttendancePageState();
}

class AttendancePageState extends State<AttendancePage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  String academicYear = '';
  late String selectedMonth = "";

  bool _isSpinnerInitialized = false;

  late AttendanceViewModel dis;

  @override
  void initState() {
    super.initState();
    dis = Provider.of<AttendanceViewModel>(context, listen: false);
    academicYear = _getAcademicYear(_focusedDay);
    selectedMonth = _monthName(_focusedDay);

    if (_focusedDay.weekday == DateTime.sunday) {
      _selectedDay = _focusedDay;
    }

    final SecureStorage secureStorage = SecureStorage();

    WidgetsBinding.instance.addPostFrameCallback((t) async {
      // await dis.getStudentList();
      if (dis.studentsList.isNotEmpty) {
        final id = await secureStorage.readInt('selected_student_id');
        if (id != null && dis.studentsList.isNotEmpty) {
          final matchedStudent = dis.studentsList.firstWhere(
            (student) => student.studentId == id,
            orElse: () => dis.studentsList[0],
          );

          await dis.setSelectedStudent(
            matchedStudent,
            _monthNameToNumber(selectedMonth),
          );
        } else {
          await dis.setSelectedStudent(
            dis.studentsList[0],
            _monthNameToNumber(selectedMonth),
          );
        }
      }
      setState(() {
        _isSpinnerInitialized = true;
      });
    });
  }

  // Academic year months (June to May)
  List<String> get _months => [
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
    'January',
    'February',
    'March',
    'April',
    'May',
  ];

  String _monthName(DateTime date) {
    int monthIndex = date.month;
    if (monthIndex >= 6) {
      return _months[monthIndex - 6]; // June (6) → index 0
    } else {
      return _months[monthIndex + 6]; // Jan (1) → index 7
    }
  }

  String _getAcademicYear(DateTime date) {
    final currentYear = date.year;
    if (date.month >= 6) {
      return '$currentYear-${currentYear + 1}';
    } else {
      return '${currentYear - 1}-$currentYear';
    }
  }

  int _monthNameToNumber(String month) {
    int index = _months.indexOf(month); // 0-based index: June=0
    return index < 7 ? index + 6 : index - 6;
  }

  int _getYearForAcademicMonth(String month) {
    final currentDate = DateTime.now();
    final currentYear = currentDate.year;
    final actualMonth = _monthNameToNumber(month) % 12;

    if (currentDate.month < 6 && actualMonth >= 6) {
      return currentYear - 1;
    } else if (currentDate.month >= 6 && actualMonth < 6) {
      return currentYear + 1;
    } else {
      return currentYear;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<AttendanceViewModel>(
        builder: (context, model, _) {
          // Show error message
          if (model.attendanceError != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      'Error: ${model.attendanceError}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      model.fetchAttendanceData(
                        model.selectedStudent?.studentId ?? 0,
                        _monthNameToNumber(selectedMonth),
                      );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          return Stack(
            children: [
              SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height,
                  ),
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 140,
                            child: SvgPicture.asset(
                              'assets/toolbarbg.svg',
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 40,
                            left: 0,
                            right: 0,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.arrow_back,
                                            color: Colors.white,
                                          ),
                                          onPressed: () =>
                                              Navigator.pop(context),
                                        ),
                                        const Text(
                                          'Attendance',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(30),
                                        color: Colors.white,
                                      ),
                                      child: DropdownButton<StudentList>(
                                        value: model.selectedStudent,
                                        underline: const SizedBox(),
                                        isDense: true,
                                        isExpanded: true,
                                        items: model.studentsList.map((item) {
                                          return DropdownMenuItem<StudentList>(
                                            value: item,
                                            child: Text(
                                              "${item.studentFirstName} (${item.className.toString().replaceAll("Class", "")}-${item.sectionName})",
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              overflow: TextOverflow.visible,
                                              softWrap: true,
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (val) =>
                                            model.setSelectedStudent(
                                              val,
                                              _monthNameToNumber(selectedMonth),
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            top: 90,
                            left: 0,
                            right: 0,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Card(
                                elevation: 4.0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Title row
                                      Container(
                                        width: double.infinity,

                                        child: const Text(
                                          'Current Month Attendance',
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),

                                        ),
                                      ),
                                      const SizedBox(height: 8),

                                      // Stats row
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          _buildStatColumn(
                                            'Days',
                                            '${dis.attendanceModel?.getAttendanceWithSummary?.summaryMonth?.totalDays}',
                                            Colors.orange,
                                          ),
                                          _buildStatColumn(
                                            'Present',
                                            '${dis.attendanceModel?.getAttendanceWithSummary?.summaryMonth?.presentDays}',
                                            Colors.green,
                                          ),
                                          _buildStatColumn(
                                            'Absent',
                                            '${dis.attendanceModel?.getAttendanceWithSummary?.summaryMonth?.absentDays}',
                                            Colors.red,
                                          ),
                                          _buildStatColumn(
                                            'Holidays',
                                            '${dis.attendanceModel?.getAttendanceWithSummary?.summaryMonth?.holidays}',
                                            Colors.purple,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height:60),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8.0,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      _buildDropdown(_months, selectedMonth, (
                                        value,
                                      ) {
                                        if (value != null &&
                                            _isSpinnerInitialized) {
                                          setState(() {
                                            selectedMonth = value;
                                            final year =
                                                _getYearForAcademicMonth(value);
                                            final monthNumber =
                                                _monthNameToNumber(value) % 12;
                                            _focusedDay = DateTime(
                                              year,
                                              monthNumber == 0
                                                  ? 12
                                                  : monthNumber,
                                              1,
                                            );
                                            academicYear = _getAcademicYear(
                                              _focusedDay,
                                            );
                                          });
                                          dis.fetchAttendanceData(
                                            model.selectedStudent?.studentId ??
                                                0,
                                            _monthNameToNumber(value),
                                          );
                                        }
                                      }),
                                      const SizedBox(width: 8),
                                    ],
                                  ),
                                  CupertinoButton(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    color: Colors.blue,
                                    borderRadius: BorderRadius.circular(8),
                                    child: const Text(
                                      'Apply Leave',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    onPressed: () => _showLeaveRequestDialog(),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 0,
                              ),
                              child: Card(
                                elevation: 4.0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                                child: Container(
                                  height:
                                      MediaQuery.of(context).size.height * 0.45,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: SizedBox(
                                    height:
                                        MediaQuery.of(context).size.height *
                                        0.45,
                                    child: TableCalendar(
                                      firstDay: DateTime(
                                        DateTime.now().year - 1,
                                        6,
                                        1,
                                      ),
                                      lastDay: DateTime(
                                        DateTime.now().year + 1,
                                        5,
                                        31,
                                      ),
                                      focusedDay: _focusedDay,
                                      calendarFormat: CalendarFormat.month,
                                      availableCalendarFormats: const {
                                        CalendarFormat.month: 'Month',
                                      },
                                      rowHeight: 45.0,
                                      daysOfWeekHeight: 16.0,
                                      shouldFillViewport: false,
                                      sixWeekMonthsEnforced: false,
                                      headerStyle: const HeaderStyle(
                                        titleTextStyle: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        formatButtonVisible: false,
                                        titleCentered: true,
                                        headerPadding: EdgeInsets.symmetric(
                                          vertical: 4.0,
                                        ),
                                        headerMargin: EdgeInsets.only(
                                          bottom: 4.0,
                                        ),
                                      ),
                                      calendarStyle: const CalendarStyle(
                                        outsideDaysVisible: false,
                                        isTodayHighlighted: true,
                                      ),
                                      selectedDayPredicate: (day) =>
                                          isSameDay(_selectedDay, day),
                                      onDaySelected: (selectedDay, focusedDay) {
                                        setState(() {
                                          _selectedDay = selectedDay;
                                          _focusedDay = focusedDay;
                                          academicYear = _getAcademicYear(
                                            focusedDay,
                                          );
                                          selectedMonth = _monthName(
                                            focusedDay,
                                          );
                                        });
                                      },
                                      onPageChanged: (focusedDay) {
                                        final now = DateTime.now();
                                        final currentAcademicYearEnd = DateTime(
                                          now.month >= 6
                                              ? now.year + 1
                                              : now.year,
                                          5,
                                          31,
                                        );
                                        final currentMonth =
                                            DateTime.now().month;
                                        final currentYear = DateTime.now().year;

                                        final isTryingToGoForward = focusedDay
                                            .isAfter(currentAcademicYearEnd);
                                        final isInMayOfCurrentYear =
                                            currentMonth == 6 &&
                                            focusedDay.month == 6 &&
                                            focusedDay.year == currentYear;

                                        if (isTryingToGoForward ||
                                            isInMayOfCurrentYear) {
                                          setState(() {
                                            _focusedDay = _focusedDay;
                                          });
                                          return;
                                        }

                                        setState(() {
                                          _focusedDay = focusedDay;
                                          academicYear = _getAcademicYear(
                                            focusedDay,
                                          );
                                          selectedMonth = _monthName(
                                            focusedDay,
                                          );
                                        });

                                        dis.fetchAttendanceData(
                                          model.selectedStudent?.studentId ?? 0,
                                          _monthNameToNumber(selectedMonth),
                                        );
                                      },
                                      calendarBuilders: CalendarBuilders(
                                        markerBuilder: (context, date, events) {
                                          // 1) only show markers for current month
                                          if (!_isDateInCurrentMonth(date)) {
                                            return const SizedBox();
                                          }

                                          // 2) Sundays override → purple
                                          if (date.weekday == DateTime.sunday) {
                                            return _buildDayCell(
                                              date,
                                              Colors.purple,
                                            );
                                          }

                                          // 3) find status for this date from API data
                                          final attendanceDetails = dis
                                              .attendanceModel
                                              ?.getAttendanceWithSummary
                                              ?.attendanceDetails;
                                          final status = _getStatusForDate(
                                            date,
                                            attendanceDetails,
                                          );

                                          // 4) pick color for this status
                                          final color =
                                              getAttendanceColorFromStatus(
                                                status,
                                              );

                                          if (color != null) {
                                            return _buildDayCell(date, color);
                                          }

                                          return const SizedBox();
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),

                            Positioned(
                              top: 90,
                              left: 0,
                              right: 0,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 0,
                                ),
                                child: Card(
                                  elevation: 4.0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Title row
                                        Container(
                                          width: double.infinity,

                                          child: const Text(
                                            'Annual Attendance',
                                            style: TextStyle(
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                            ),

                                          ),
                                        ),
                                        const SizedBox(height: 8),

                                        // Stats row
                                        Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                          children: [
                                            _buildStatColumn(
                                              'Completed',
                                              '${dis.attendanceModel?.getAttendanceWithSummary?.summaryTotal?.totalDays}',
                                              Colors.orange,
                                            ),
                                            _buildStatColumn(
                                              'Present',
                                              '${dis.attendanceModel?.getAttendanceWithSummary?.summaryTotal?.presentDays}',
                                              Colors.green,
                                            ),
                                            _buildStatColumn(
                                              'Absent',
                                              '${dis.attendanceModel?.getAttendanceWithSummary?.summaryTotal?.absentDays}',
                                              Colors.red,
                                            ),
                                            _buildStatColumn(
                                              'Holidays',
                                              '${dis.attendanceModel?.getAttendanceWithSummary?.summaryTotal?.holidays}',
                                              Colors.purple,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (model.isLoadingAttendance)
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        backgroundColor: Colors.grey.withValues(alpha: 0.2),
                      ),
                      const SizedBox(height: 16),
                      const Text('Loading attendance data...'),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  bool _isDateInCurrentMonth(DateTime date) {
    return date.month == _focusedDay.month && date.year == _focusedDay.year;
  }

  Widget _buildDayCell(DateTime date, Color backgroundColor) {
    return Container(
      alignment: Alignment.bottomCenter,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 1),
                height: 8,
                width: 8,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(
    List<String> items,
    String selectedItem,
    ValueChanged<String?> onChanged,
  ) {
    return DropdownButton<String>(
      value: selectedItem,
      underline: Container(),
      items: items
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildStatColumn(String title, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 14)),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              height: 8,
              width: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5.0),
                color: color,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showLeaveRequestDialog() {
    showCupertinoDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return LeaveRequestDialog(
          onSubmit: (selectedDate, reason) {
            _showLeaveSuccessDialog();
          },
        );
      },
    );
  }

  void _showLeaveSuccessDialog() {
    showCupertinoDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: const Column(
            children: <Widget>[
              Icon(
                CupertinoIcons.check_mark_circled,
                size: 60.0,
                color: Colors.green,
              ),
              SizedBox(height: 8.0),
              Text('Success', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: const Column(
            children: [
              SizedBox(height: 8.0),
              Text(
                'Leave applied successfully!',
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
          actions: <Widget>[
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                'OK',
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Map status -> color (same mapping as your Android when)
  Color? getAttendanceColorFromStatus(int? status) {
    switch (status) {
      case null:
      case 0:
        return null;
      case 1:
      case 2:
        return Colors.yellow; // half-day or similar
      case 3:
        return Colors.green; // present
      case 4:
        return Colors.red;
      case 5:
        return Colors.purple;
      default:
        return null;
    }
  }

  /// Try to extract attendance status for a given date from attendanceDetails.
  /// attendanceDetails can be List<Map> or List<AttendanceModel> (defensive).
  int? _getStatusForDate(
    DateTime date,
    List<AttendanceDetails>? attendanceDetails,
  ) {
    if (attendanceDetails == null) return null;

    for (final item in attendanceDetails) {
      DateTime? itemDate;
      int? status;

      // If item is a Map (raw JSON)
      if (item is Map) {
        final dateVal = item.attendanceDate;
        if (dateVal != null) {
          // date string like "2025-12-05" — parse safely (ignore time part)
          final ds = dateVal.toString().split(' ').first;
          itemDate = DateTime.tryParse(ds);
        }

        final statusVal = item.attendanceStatus;
        if (statusVal != null) {
          status = statusVal;
        }
      } else {
        // Assume a model object with common fields
        try {
          // Common field names used in models
          final dyn = item;
          // try attendanceDate field
          if (dyn.attendanceDate is DateTime) {
            itemDate = dyn.attendanceDate as DateTime;
          } else if (dyn.attendanceDate != null) {
            final ds = dyn.attendanceDate.toString().split(' ').first;
            itemDate = DateTime.tryParse(ds);
          } else if (dyn.attendanceDate != null) {
            final ds = dyn.attendanceDate.toString().split(' ').first;
            itemDate = DateTime.tryParse(ds);
          }

          // status fields
          if (dyn.attendanceStatus != null) {
            final s = dyn.attendanceStatus;
            status = s is int ? s : int.tryParse(s.toString());
          }
        } catch (_) {
          // ignore and continue
        }
      }

      if (itemDate != null) {
        if (itemDate.year == date.year &&
            itemDate.month == date.month &&
            itemDate.day == date.day) {
          return status;
        }
      }
    }

    return null;
  }
}
