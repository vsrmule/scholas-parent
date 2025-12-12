class CommunicationResponse {
  int? teacherSubjectId;
  int? subjectId;
  int? userid;
  int? academicYearId;
  String? createdby;
  String? createddate;
  String? lastmodifiedby;
  String? lastmodifieddate;
  int? classId;
  int? sectionId;
  String? subjectName;
  String? userName;
  String? academicYearName;
  String? className;
  String? sectionName;
  String? isClassTeacher;
  int? schoolId;
  String? schoolName;
  String? isActive;

  CommunicationResponse({
    this.teacherSubjectId,
    this.subjectId,
    this.userid,
    this.academicYearId,
    this.createdby,
    this.createddate,
    this.lastmodifiedby,
    this.lastmodifieddate,
    this.classId,
    this.sectionId,
    this.subjectName,
    this.userName,
    this.academicYearName,
    this.className,
    this.sectionName,
    this.isClassTeacher,
    this.schoolId,
    this.schoolName,
    this.isActive,
  });

  factory CommunicationResponse.fromJson(Map<String, dynamic> json) {
    return CommunicationResponse(
      teacherSubjectId: json['teacher_subject_id'],
      subjectId: json['subject_id'],
      userid: json['userid'],
      academicYearId: json['academic_year_id'],
      createdby: json['createdby'],
      createddate: json['createddate'],
      lastmodifiedby: json['lastmodifiedby'],
      lastmodifieddate: json['lastmodifieddate'],
      classId: json['class_id'],
      sectionId: json['section_id'],
      subjectName: json['subject_name'],
      userName: json['user_name'],
      academicYearName: json['academic_year_name'],
      className: json['class_name'],
      sectionName: json['section_name'],
      isClassTeacher: json['is_class_teacher'],
      schoolId: json['school_id'],
      schoolName: json['school_name'],
      isActive: json['is_active'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['teacher_subject_id'] = teacherSubjectId;
    data['subject_id'] = subjectId;
    data['userid'] = userid;
    data['academic_year_id'] = academicYearId;
    data['createdby'] = createdby;
    data['createddate'] = createddate;
    data['lastmodifiedby'] = lastmodifiedby;
    data['lastmodifieddate'] = lastmodifieddate;
    data['class_id'] = classId;
    data['section_id'] = sectionId;
    data['subject_name'] = subjectName;
    data['user_name'] = userName;
    data['academic_year_name'] = academicYearName;
    data['class_name'] = className;
    data['section_name'] = sectionName;
    data['is_class_teacher'] = isClassTeacher;
    data['school_id'] = schoolId;
    data['school_name'] = schoolName;
    data['is_active'] = isActive;
    return data;
  }
}
