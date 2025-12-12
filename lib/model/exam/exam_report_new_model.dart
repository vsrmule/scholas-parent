class ExamReportNewModel {
  final ExamReports? examReports;
  final List<OverallTotal> overallTotal;

  ExamReportNewModel({
    this.examReports,
    required this.overallTotal,
  });

  factory ExamReportNewModel.fromJson(Map<String, dynamic> json) {
    return ExamReportNewModel(
      examReports: json['exam_reports'] != null
          ? ExamReports.fromJson(json['exam_reports'])
          : null,
      overallTotal: json['overall_total'] != null
          ? List<OverallTotal>.from(
              json['overall_total'].map((x) => OverallTotal.fromJson(x)))
          : [],
    );
  }
}

class ExamReports {
  final List<Subject> stlanguage;
  final List<Subject> ndlanguage;
  final List<Subject> English;
  final List<Subject> Mathematics;
  final List<Subject> Science;
  final List<Subject> Socialstudies;
  final List<Subject> Computer;
  final List<Subject> gk;
  final List<Subject> ValueEduandlifeskills;
  final List<Subject> Artsandcultureeducation;
  final List<Subject> Healthandphysicaleducation;
  final List<Subject> Workandcomputereducation;

  ExamReports({
    required this.stlanguage,
    required this.ndlanguage,
    required this.English,
    required this.Mathematics,
    required this.Science,
    required this.Socialstudies,
    required this.Computer,
    required this.gk,
    required this.ValueEduandlifeskills,
    required this.Artsandcultureeducation,
    required this.Healthandphysicaleducation,
    required this.Workandcomputereducation,
  });

  factory ExamReports.fromJson(Map<String, dynamic> json) {
    return ExamReports(
      stlanguage: json['1st_language'] != null
          ? List<Subject>.from(
              json['1st_language'].map((x) => Subject.fromJson(x)))
          : [],
      ndlanguage: json['2nd_language'] != null
          ? List<Subject>.from(
              json['2nd_language'].map((x) => Subject.fromJson(x)))
          : [],
      English: json['English'] != null
          ? List<Subject>.from(json['English'].map((x) => Subject.fromJson(x)))
          : [],
      Mathematics: json['Mathematics'] != null
          ? List<Subject>.from(
              json['Mathematics'].map((x) => Subject.fromJson(x)))
          : [],
      Science: json['Science'] != null
          ? List<Subject>.from(json['Science'].map((x) => Subject.fromJson(x)))
          : [],
      Socialstudies: json['Social_studies'] != null
          ? List<Subject>.from(
              json['Social_studies'].map((x) => Subject.fromJson(x)))
          : [],
      Computer: json['Computer'] != null
          ? List<Subject>.from(json['Computer'].map((x) => Subject.fromJson(x)))
          : [],
      gk: json['gk'] != null
          ? List<Subject>.from(json['gk'].map((x) => Subject.fromJson(x)))
          : [],
      ValueEduandlifeskills: json['Value_Edu_and_life_skills'] != null
          ? List<Subject>.from(
              json['Value_Edu_and_life_skills'].map((x) => Subject.fromJson(x)))
          : [],
      Artsandcultureeducation: json['Arts_and_culture_education'] != null
          ? List<Subject>.from(json['Arts_and_culture_education']
              .map((x) => Subject.fromJson(x)))
          : [],
      Healthandphysicaleducation: json['Health_and_physical_education'] != null
          ? List<Subject>.from(json['Health_and_physical_education']
              .map((x) => Subject.fromJson(x)))
          : [],
      Workandcomputereducation: json['Work_and_computer_education'] != null
          ? List<Subject>.from(json['Work_and_computer_education']
              .map((x) => Subject.fromJson(x)))
          : [],
    );
  }
}

class Subject {
  final String? examName;
  final double? marks;
  final String? gradeName;
  final String? subjectName;

  Subject({
    this.examName,
    this.marks,
    this.gradeName,
    this.subjectName,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      examName: json['exam_name'],
      marks: json['marks'] != null ? double.parse(json['marks'].toString()) : null,
      gradeName: json['grade_name'],
      subjectName: json['subject_name'],
    );
  }
}

class OverallTotal {
  final double? averageMarks;
  final String? gradeName;
  final int? gradePoints;

  OverallTotal({
    this.averageMarks,
    this.gradeName,
    this.gradePoints,
  });

  factory OverallTotal.fromJson(Map<String, dynamic> json) {
    return OverallTotal(
      averageMarks: json['average_marks'] != null
          ? double.parse(json['average_marks'].toString())
          : null,
      gradeName: json['grade_name'],
      gradePoints: json['grade_points'],
    );
  }
}

// Exceptions
class NoExamReportNewDataException implements Exception {
  final String message;
  NoExamReportNewDataException(this.message);
  @override
  String toString() => 'NoExamReportNewDataException: $message';
}

class FetchExamReportNewException implements Exception {
  final String message;
  FetchExamReportNewException(this.message);
  @override
  String toString() => 'FetchExamReportNewException: $message';
}
