import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:scholas/model/attendance_response_model.dart';
import 'package:scholas/model/exam/exam_report_model.dart';
import 'package:scholas/model/exam/exam_report_new_model.dart';
import 'package:scholas/model/home_work_response_model.dart';
import 'package:scholas/model/student/student_response.dart';

import '../data/api_urls.dart';
import '../data/base_api_client.dart';
import '../model/otp/otp_response.dart';

class StudentRepository {
  final BaseApiClient _apiClient = BaseApiClient();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  OtpResponse? otpresponse;
  Future<StudentResponse> getstudents(
    BuildContext context,
    String email,
  ) async {
    try {
      final String? token = await _storage.read(key: "auth_token");
      debugPrint("Token: $token");

      final headers = {
        "Content-Type": "application/json",
        // "Authorization": "Bearer $token"
      };

      final response = await _apiClient.get<StudentResponse>(
        "${ApiConstants.students}?email=$email",
        fromJson: (json) => StudentResponse.fromJson(json),
        headers: headers,
      );

      return response;
    } catch (e) {
      throw FetchProfileException('Failed to fetch students: $e');
    }
  }

  Future<List<AttendanceModel>> getStudentAttendancebyId(
    String studentId,int month
  ) async {
    try {
      final String? token = await _storage.read(key: "auth_token");
      debugPrint("Token: $token");

      final headers = {
        "Content-Type": "application/json",
        // "Authorization": "Bearer $token"
      };
      final loginresponse = await _storage.read(key: 'loginResponse');
      otpresponse = OtpResponse.fromJson(jsonDecode(loginresponse!));
      final response = await _apiClient.get<List<AttendanceModel>>(
        "${ApiConstants.studentattendance}?_student_id=$studentId&_academic_year_id=${otpresponse?.academicYearId}&_school_id=${otpresponse?.schoolId}&_month=$month",
        fromJson:
            (json) =>
                (json as List)
                    .map(
                      (data) => AttendanceModel.fromJson(
                        data as Map<String, dynamic>,
                      ),
                    )
                    .toList(),
        headers: headers,
      );

      if (response.isEmpty) {
        debugPrint("No attendance data found for student $studentId");
        throw NoAttendanceDataException(
          'No attendance data found for this student.',
        );
      }

      return response;
    } catch (e) {
      if (e is NoAttendanceDataException) rethrow;
      throw FetchAttendanceException('Failed to fetch student attendance: $e');
    }
  }

  Future<List<HomeWorkResponse>> getStudentHomeworkById(
    String studentId,
    String homeworkDate,
  ) async {
    try {
      final String? token = await _storage.read(key: "auth_token");
      debugPrint("Token: $token");

      final loginresponse = await _storage.read(key: 'loginResponse');
      otpresponse = OtpResponse.fromJson(jsonDecode(loginresponse!));
      final headers = {
        "Content-Type": "application/json",
        // "Authorization": "Bearer $token"
      };

      final response = await _apiClient.get<List<HomeWorkResponse>>(
        "${ApiConstants.studenthomework}?_student_id=$studentId&_homework_date=$homeworkDate&user_id=${otpresponse!.userId}",
        fromJson:
            (json) =>
                (json as List)
                    .map(
                      (data) => HomeWorkResponse.fromJson(
                        data as Map<String, dynamic>,
                      ),
                    )
                    .toList(),
        headers: headers,
      );

      if (response.isEmpty) {
        debugPrint(
          "No homework data found for student $studentId on $homeworkDate",
        );
        throw NoHomeworkDataException(
          'No homework found for the selected date.',
        );
      }

      return response;
    } catch (e) {
      if (e is NoHomeworkDataException) rethrow;
      throw FetchHomeworkException('Failed to fetch student homework: $e');
    }
  }

  Future<List<ExamReportModel>> getStudentExamReportsById(
    String studentId,
  ) async {
    try {
      final String? token = await _storage.read(key: "auth_token");
      debugPrint("Token: $token");

      final headers = {
        "Content-Type": "application/json",
        // "Authorization": "Bearer $token"
      };

      final response = await _apiClient.get<List<ExamReportModel>>(
        "${ApiConstants.examreport}?_student_id=$studentId",
        fromJson:
            (json) =>
                (json as List)
                    .map(
                      (data) => ExamReportModel.fromJson(
                        data as Map<String, dynamic>,
                      ),
                    )
                    .toList(),
        headers: headers,
      );

      if (response.isEmpty) {
        debugPrint("No exam report data found for student $studentId");
        throw NoExamReportDataException(
          'No exam reports found for this student.',
        );
      }

      return response;
    } catch (e) {
      if (e is NoExamReportDataException) rethrow;
      throw FetchExamReportException('Failed to fetch student exam reports: $e');
    }
  }

  Future<ExamReportNewModel> getStudentExamReportsNewById(
    String studentId,
  ) async {
    try {
      final String? token = await _storage.read(key: "auth_token");
      debugPrint("Token: $token");

      final headers = {
        "Content-Type": "application/json",
        // "Authorization": "Bearer $token"
      };

      final response = await _apiClient.get<ExamReportNewModel>(
        "${ApiConstants.examreport}?_student_id=$studentId",
        fromJson: (json) => ExamReportNewModel.fromJson(json as Map<String, dynamic>),
        headers: headers,
      );

      if (response.examReports == null) {
        debugPrint("No new exam report data found for student $studentId");
        throw NoExamReportNewDataException(
          'No new exam reports found for this student.',
        );
      }

      return response;
    } catch (e) {
      if (e is NoExamReportNewDataException) rethrow;
      throw FetchExamReportNewException('Failed to fetch new student exam reports: $e');
    }
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => 'AuthException: $message';
}

class FetchProfileException implements Exception {
  final String message;
  FetchProfileException(this.message);
  @override
  String toString() => 'FetchProfileException: $message';
}

class FetchAttendanceException implements Exception {
  final String message;
  FetchAttendanceException(this.message);
  @override
  String toString() => 'FetchAttendanceException: $message';
}

class FetchHomeworkException implements Exception {
  final String message;
  FetchHomeworkException(this.message);
  @override
  String toString() => 'FetchHomeworkException: $message';
}

class NoHomeworkDataException implements Exception {
  final String message;
  NoHomeworkDataException(this.message);
  @override
  String toString() => 'NoHomeworkDataException: $message';
}

class NoAttendanceDataException implements Exception {
  final String message;
  NoAttendanceDataException(this.message);
  @override
  String toString() => 'NoAttendanceDataException: $message';
}
