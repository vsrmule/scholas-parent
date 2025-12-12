class ExamReportModel {
  final int? examId;
  final String? examName;
  final String? subjectName;
  final String? gradeName;
  final double? marks;
  final double? maxMarks;
  final int? studentId;
  final int? subjectId;
  final int? academicYearId;
  final String? academicYearName;
  final int? classId;
  final String? className;
  final int? sectionId;
  final String? sectionName;
  final int? schoolId;
  final bool? isActive;

  ExamReportModel({
    this.examId,
    this.examName,
    this.subjectName,
    this.gradeName,
    this.marks,
    this.maxMarks,
    this.studentId,
    this.subjectId,
    this.academicYearId,
    this.academicYearName,
    this.classId,
    this.className,
    this.sectionId,
    this.sectionName,
    this.schoolId,
    this.isActive,
  });

  factory ExamReportModel.fromJson(Map<String, dynamic> json) {
    return ExamReportModel(
      examId: json['exam_id'],
      examName: json['exam_name'],
      subjectName: json['subject_name'],
      gradeName: json['grade_name'],
      marks: json['marks'] != null ? double.parse(json['marks'].toString()) : null,
      maxMarks: json['max_marks'] != null ? double.parse(json['max_marks'].toString()) : null,
      studentId: json['student_id'],
      subjectId: json['subject_id'],
      academicYearId: json['academic_year_id'],
      academicYearName: json['academic_year_name'],
      classId: json['class_id'],
      className: json['class_name'],
      sectionId: json['section_id'],
      sectionName: json['section_name'],
      schoolId: json['school_id'],
      isActive: json['is_active'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exam_id': examId,
      'exam_name': examName,
      'subject_name': subjectName,
      'grade_name': gradeName,
      'marks': marks,
      'max_marks': maxMarks,
      'student_id': studentId,
      'subject_id': subjectId,
      'academic_year_id': academicYearId,
      'academic_year_name': academicYearName,
      'class_id': classId,
      'class_name': className,
      'section_id': sectionId,
      'section_name': sectionName,
      'school_id': schoolId,
      'is_active': isActive,
    };
  }
}

// Helper classes for grade calculations
class GradeUtils {
  static final Map<String, int> gradePoints = {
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

  static String getBestGrade(List<String?> grades) {
    if (grades.isEmpty) return 'E';
    return grades.where((g) => g != null).map((g) => g!).reduce((a, b) {
      final pointA = gradePoints[a] ?? 0;
      final pointB = gradePoints[b] ?? 0;
      return pointA >= pointB ? a : b;
    });
  }

  static String calculateFinalGrade(String faGrade, String sa1Grade, String sa2Grade) {
    final grades = [faGrade, sa1Grade, sa2Grade];
    final validPoints = grades.map((g) => gradePoints[g] ?? 0).toList();
    
    if (validPoints.isEmpty) return 'E';
    
    final avgPoint = validPoints.reduce((a, b) => a + b) / validPoints.length;
    final roundedPoint = avgPoint.round();
    
    return pointToGrade(roundedPoint);
  }

  static String pointToGrade(int point) {
    for (final entry in gradePoints.entries) {
      if (entry.value == point) {
        return entry.key;
      }
    }
    return 'E';
  }

  static int getGradePoint(String grade) {
    return gradePoints[grade] ?? 0;
  }
}

class GradeUtilsGrade {
  static String getBestGrade(int value) {
    if (value >= 10) {
      return "A1";
    } else if (value == 9) {
      return "A2";
    } else if (value == 8) {
      return "B1";
    } else if (value == 7) {
      return "B2";
    } else if (value == 6) {
      return "C1";
    } else if (value == 5) {
      return "C2";
    } else if (value == 4) {
      return "D1";
    } else if (value == 3) {
      return "D2";
    } else if (value == 2) {
      return "E";
    } else {
      return "N/A"; // fallback for unknown or invalid scores
    }
  }
}

// Exceptions
class NoExamReportDataException implements Exception {
  final String message;
  NoExamReportDataException(this.message);
  @override
  String toString() => 'NoExamReportDataException: $message';
}

class FetchExamReportException implements Exception {
  final String message;
  FetchExamReportException(this.message);
  @override
  String toString() => 'FetchExamReportException: $message';
}
