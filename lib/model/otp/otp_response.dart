class OtpResponse {
  String? message;
  String? userId;
  String? userName;
  String? schoolId;
  String? schoolName;
  String? academicYearId;
  String? academicYearName;
  String? roleId;
  String? roleName;
  String? phonenumber;
  String? logo;
  String? passwordFlag;
  String? showMarks;

  OtpResponse({
    this.message,
    this.userId,
    this.userName,
    this.schoolId,
    this.schoolName,
    this.academicYearId,
    this.academicYearName,
    this.roleId,
    this.roleName,
    this.phonenumber,
    this.logo,
    this.passwordFlag,
    this.showMarks,
  });

  OtpResponse.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    userId = json['user_id'];
    userName = json['user_name'];
    schoolId = json['school_id'];
    schoolName = json['school_name'];
    academicYearId = json['academic_year_id'];
    academicYearName = json['academic_year_name'];
    roleId = json['role_id'];
    roleName = json['role_name'];
    phonenumber = json['phonenumber'];
    logo = json['logo'];
    passwordFlag = json['password_flag'];
    showMarks = json['show_marks'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['user_id'] = userId;
    data['user_name'] = userName;
    data['school_id'] = schoolId;
    data['school_name'] = schoolName;
    data['academic_year_id'] = academicYearId;
    data['academic_year_name'] = academicYearName;
    data['role_id'] = roleId;
    data['role_name'] = roleName;
    data['phonenumber'] = phonenumber;
    data['logo'] = logo;
    data['password_flag'] = passwordFlag;
    data['show_marks'] = showMarks;
    return data;
  }
}
