class HomeWorkResponse {
  int? homeworkId;
  String? homeworkDetails;
  String? homeworkDate;
  String? subjectName;
  String? attachments;

  HomeWorkResponse({
    this.homeworkId,
    this.homeworkDetails,
    this.homeworkDate,
    this.subjectName,
    this.attachments,
  });

  factory HomeWorkResponse.fromJson(Map<String, dynamic> json) {
    return HomeWorkResponse(
      homeworkId: json['homework_id'],
      homeworkDetails: json['homework_details'],
      homeworkDate: json['homework_date'],
      subjectName: json['subject_name'],
      attachments: json['attachments'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'homework_id': homeworkId,
      'homework_details': homeworkDetails,
      'homework_date': homeworkDate,
      'subject_name': subjectName,
      'attachments': attachments,
    };
  }
}
