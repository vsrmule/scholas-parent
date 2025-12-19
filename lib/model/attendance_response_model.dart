class AttendanceModel {
  GetAttendanceWithSummary? getAttendanceWithSummary;

  AttendanceModel({this.getAttendanceWithSummary});

  AttendanceModel.fromJson(Map<String, dynamic> json) {
    getAttendanceWithSummary = json['get_attendance_with_summary'] != null
        ? new GetAttendanceWithSummary.fromJson(
        json['get_attendance_with_summary'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.getAttendanceWithSummary != null) {
      data['get_attendance_with_summary'] =
          this.getAttendanceWithSummary!.toJson();
    }
    return data;
  }
}

class GetAttendanceWithSummary {
  SummaryMonth? summaryMonth;
  SummaryTotal? summaryTotal;
  List<AttendanceDetails>? attendanceDetails;

  GetAttendanceWithSummary(
      {this.summaryMonth, this.summaryTotal, this.attendanceDetails});

  GetAttendanceWithSummary.fromJson(Map<String, dynamic> json) {
    summaryMonth = json['summary_month'] != null
        ? new SummaryMonth.fromJson(json['summary_month'])
        : null;
    summaryTotal = json['summary_total'] != null
        ? new SummaryTotal.fromJson(json['summary_total'])
        : null;
    if (json['attendance_details'] != null) {
      attendanceDetails = <AttendanceDetails>[];
      json['attendance_details'].forEach((v) {
        attendanceDetails!.add(new AttendanceDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.summaryMonth != null) {
      data['summary_month'] = this.summaryMonth!.toJson();
    }
    if (this.summaryTotal != null) {
      data['summary_total'] = this.summaryTotal!.toJson();
    }
    if (this.attendanceDetails != null) {
      data['attendance_details'] =
          this.attendanceDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SummaryMonth {
  double? totalDays;
  double? presentDays;
  double? absentDays;
  double? holidays;

  SummaryMonth(
      {this.totalDays, this.presentDays, this.absentDays, this.holidays});

  SummaryMonth.fromJson(Map<String, dynamic> json) {
    totalDays = json['total_days'];
    presentDays = json['present_days'];
    absentDays = json['absent_days'];
    holidays = json['holidays'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total_days'] = this.totalDays;
    data['present_days'] = this.presentDays;
    data['absent_days'] = this.absentDays;
    data['holidays'] = this.holidays;
    return data;
  }
}

class SummaryTotal {
  double? totalDays;
  double? presentDays;
  double? absentDays;
  double? holidays;

  SummaryTotal(
      {this.totalDays, this.presentDays, this.absentDays, this.holidays});

  SummaryTotal.fromJson(Map<String, dynamic> json) {
    totalDays = json['total_days'];
    presentDays = json['present_days'];
    absentDays = json['absent_days'];
    holidays = json['holidays'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total_days'] = this.totalDays;
    data['present_days'] = this.presentDays;
    data['absent_days'] = this.absentDays;
    data['holidays'] = this.holidays;
    return data;
  }
}

class AttendanceDetails {
  String? attendanceDate;
  int? attendanceStatus;

  AttendanceDetails({this.attendanceDate, this.attendanceStatus});

  AttendanceDetails.fromJson(Map<String, dynamic> json) {
    attendanceDate = json['attendance_date'];
    attendanceStatus = json['attendance_status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['attendance_date'] = this.attendanceDate;
    data['attendance_status'] = this.attendanceStatus;
    return data;
  }
}