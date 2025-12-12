class StudentResponse {
  final List<StudentList>? studentlist;

  StudentResponse({required this.studentlist});

  factory StudentResponse.fromJson(List<dynamic> json) {
    return StudentResponse(
      studentlist:
          json
              .map((item) => StudentList.fromJson(item as Map<String, dynamic>))
              .toList(),
    );
  }
}

class StudentList {
  int? studentId;
  String? studentFirstName;
  String? studentLastName;
  String? dob;
  int? bloodGroupId;
  String? address;
  String? city;
  int? state;
  int? country;
  String? dateOfJoin;
  dynamic dateOfExit;
  String? createdby;
  String? createddate;
  String? lastmodifiedby;
  String? lastmodifieddate;
  dynamic imageId;
  int? classId;
  int? sectionId;
  int? studentClassTeacherId;
  String? aadharCardNo;
  String? birthCertificateNo;
  String? gender;
  String? permanentAddress;
  String? caste;
  int? religionId;
  dynamic aadharCardUpload;
  dynamic casteUpload;
  dynamic birthCertificateUpload;
  dynamic previousYearsTc;
  int? rollNo;
  dynamic passportSizePhoto;
  int? academicYearId;
  String? admissionNumber;
  String? motherTongue;
  String? nationality;
  String? fatherOccupation;
  String? motherOccupation;
  int? classLastStudied;
  String? previousSchoolName;
  int? admissionTo;
  String? firstLanguage;
  String? secondLanguage;
  String? vaccination;
  String? primaryContact;
  String? bloodGroupName;
  String? stateName;
  String? countryName;
  String? className;
  String? sectionName;
  String? studentClassTeacherName;
  String? academicYearName;
  String? classLastStudiedName;
  String? admissionToClassName;
  int? fatherUserId;
  dynamic motherUserId;
  String? fatherSurname;
  String? fatherFirstname;
  dynamic motherSurname;
  dynamic motherFirstname;
  String? fatherEmail;
  dynamic motherEmail;
  String? fatherPhoneNumber;
  dynamic motherPhoneNumber;
  String? status;
  int? schoolId;
  String? schoolName;
  String? fatherAadharNumber;
  dynamic fatherAadharUpload;
  String? motherAadharNumber;
  dynamic motherAadharUpload;
  int? sibling1Id;
  dynamic sibling2Id;
  dynamic sibling3Id;
  String? thirdLanguage;
  String? sibling1Name;
  dynamic sibling2Name;
  dynamic sibling3Name;
  String? sibling1Date;
  String? sibling1Phone;
  dynamic sibling2Date;
  dynamic sibling2Phone;
  dynamic sibling3Date;
  dynamic sibling3Phone;
  String? religionName;

  StudentList({
    this.studentId,
    this.studentFirstName,
    this.studentLastName,
    this.dob,
    this.bloodGroupId,
    this.address,
    this.city,
    this.state,
    this.country,
    this.dateOfJoin,
    this.dateOfExit,
    this.createdby,
    this.createddate,
    this.lastmodifiedby,
    this.lastmodifieddate,
    this.imageId,
    this.classId,
    this.sectionId,
    this.studentClassTeacherId,
    this.aadharCardNo,
    this.birthCertificateNo,
    this.gender,
    this.permanentAddress,
    this.caste,
    this.religionId,
    this.aadharCardUpload,
    this.casteUpload,
    this.birthCertificateUpload,
    this.previousYearsTc,
    this.rollNo,
    this.passportSizePhoto,
    this.academicYearId,
    this.admissionNumber,
    this.motherTongue,
    this.nationality,
    this.fatherOccupation,
    this.motherOccupation,
    this.classLastStudied,
    this.previousSchoolName,
    this.admissionTo,
    this.firstLanguage,
    this.secondLanguage,
    this.vaccination,
    this.primaryContact,
    this.bloodGroupName,
    this.stateName,
    this.countryName,
    this.className,
    this.sectionName,
    this.studentClassTeacherName,
    this.academicYearName,
    this.classLastStudiedName,
    this.admissionToClassName,
    this.fatherUserId,
    this.motherUserId,
    this.fatherSurname,
    this.fatherFirstname,
    this.motherSurname,
    this.motherFirstname,
    this.fatherEmail,
    this.motherEmail,
    this.fatherPhoneNumber,
    this.motherPhoneNumber,
    this.status,
    this.schoolId,
    this.schoolName,
    this.fatherAadharNumber,
    this.fatherAadharUpload,
    this.motherAadharNumber,
    this.motherAadharUpload,
    this.sibling1Id,
    this.sibling2Id,
    this.sibling3Id,
    this.thirdLanguage,
    this.sibling1Name,
    this.sibling2Name,
    this.sibling3Name,
    this.sibling1Date,
    this.sibling1Phone,
    this.sibling2Date,
    this.sibling2Phone,
    this.sibling3Date,
    this.sibling3Phone,
    this.religionName,
  });

  StudentList.fromJson(Map<String, dynamic> json) {
    studentId = json['student_id'];
    studentFirstName = json['student_first_name'];
    studentLastName = json['student_last_name'];
    dob = json['dob'];
    bloodGroupId = json['blood_group_id'];
    address = json['address'];
    city = json['city'];
    state = json['state'];
    country = json['country'];
    dateOfJoin = json['date_of_join'];
    dateOfExit = json['date_of_exit'];
    createdby = json['createdby'];
    createddate = json['createddate'];
    lastmodifiedby = json['lastmodifiedby'];
    lastmodifieddate = json['lastmodifieddate'];
    imageId = json['image_id'];
    classId = json['class_id'];
    sectionId = json['section_id'];
    studentClassTeacherId = json['student_class_teacher_id'];
    aadharCardNo = json['aadhar_card_no'];
    birthCertificateNo = json['birth_certificate_no'];
    gender = json['gender'];
    permanentAddress = json['permanent_address'];
    caste = json['caste'];
    religionId = json['religion_id'];
    aadharCardUpload = json['aadhar_card_upload'];
    casteUpload = json['caste_upload'];
    birthCertificateUpload = json['birth_certificate_upload'];
    previousYearsTc = json['previous_years_tc'];
    rollNo = json['roll_no'];
    passportSizePhoto = json['passport_size_photo'];
    academicYearId = json['academic_year_id'];
    admissionNumber = json['admission_number'];
    motherTongue = json['mother_tongue'];
    nationality = json['nationality'];
    fatherOccupation = json['father_occupation'];
    motherOccupation = json['mother_occupation'];
    classLastStudied = json['class_last_studied'];
    previousSchoolName = json['previous_school_name'];
    admissionTo = json['admission_to'];
    firstLanguage = json['first_language'];
    secondLanguage = json['second_language'];
    vaccination = json['vaccination'];
    primaryContact = json['primary_contact'];
    bloodGroupName = json['blood_group_name'];
    stateName = json['state_name'];
    countryName = json['country_name'];
    className = json['class_name'];
    sectionName = json['section_name'];
    studentClassTeacherName = json['student_class_teacher_name'];
    academicYearName = json['academic_year_name'];
    classLastStudiedName = json['class_last_studied_name'];
    admissionToClassName = json['admission_to_class_name'];
    fatherUserId = json['father_user_id'];
    motherUserId = json['mother_user_id'];
    fatherSurname = json['father_surname'];
    fatherFirstname = json['father_firstname'];
    motherSurname = json['mother_surname'];
    motherFirstname = json['mother_firstname'];
    fatherEmail = json['father_email'];
    motherEmail = json['mother_email'];
    fatherPhoneNumber = json['father_phone_number'];
    motherPhoneNumber = json['mother_phone_number'];
    status = json['status'];
    schoolId = json['school_id'];
    schoolName = json['school_name'];
    fatherAadharNumber = json['father_aadhar_number'];
    fatherAadharUpload = json['father_aadhar_upload'];
    motherAadharNumber = json['mother_aadhar_number'];
    motherAadharUpload = json['mother_aadhar_upload'];
    sibling1Id = json['sibling1_id'];
    sibling2Id = json['sibling2_id'];
    sibling3Id = json['sibling3_id'];
    thirdLanguage = json['third_language'];
    sibling1Name = json['sibling1_name'];
    sibling2Name = json['sibling2_name'];
    sibling3Name = json['sibling3_name'];
    sibling1Date = json['sibling1_date'];
    sibling1Phone = json['sibling1_phone'];
    sibling2Date = json['sibling2_date'];
    sibling2Phone = json['sibling2_phone'];
    sibling3Date = json['sibling3_date'];
    sibling3Phone = json['sibling3_phone'];
    religionName = json['religion_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['student_id'] = studentId;
    data['student_first_name'] = studentFirstName;
    data['student_last_name'] = studentLastName;
    data['dob'] = dob;
    data['blood_group_id'] = bloodGroupId;
    data['address'] = address;
    data['city'] = city;
    data['state'] = state;
    data['country'] = country;
    data['date_of_join'] = dateOfJoin;
    data['date_of_exit'] = dateOfExit;
    data['createdby'] = createdby;
    data['createddate'] = createddate;
    data['lastmodifiedby'] = lastmodifiedby;
    data['lastmodifieddate'] = lastmodifieddate;
    data['image_id'] = imageId;
    data['class_id'] = classId;
    data['section_id'] = sectionId;
    data['student_class_teacher_id'] = studentClassTeacherId;
    data['aadhar_card_no'] = aadharCardNo;
    data['birth_certificate_no'] = birthCertificateNo;
    data['gender'] = gender;
    data['permanent_address'] = permanentAddress;
    data['caste'] = caste;
    data['religion_id'] = religionId;
    data['aadhar_card_upload'] = aadharCardUpload;
    data['caste_upload'] = casteUpload;
    data['birth_certificate_upload'] = birthCertificateUpload;
    data['previous_years_tc'] = previousYearsTc;
    data['roll_no'] = rollNo;
    data['passport_size_photo'] = passportSizePhoto;
    data['academic_year_id'] = academicYearId;
    data['admission_number'] = admissionNumber;
    data['mother_tongue'] = motherTongue;
    data['nationality'] = nationality;
    data['father_occupation'] = fatherOccupation;
    data['mother_occupation'] = motherOccupation;
    data['class_last_studied'] = classLastStudied;
    data['previous_school_name'] = previousSchoolName;
    data['admission_to'] = admissionTo;
    data['first_language'] = firstLanguage;
    data['second_language'] = secondLanguage;
    data['vaccination'] = vaccination;
    data['primary_contact'] = primaryContact;
    data['blood_group_name'] = bloodGroupName;
    data['state_name'] = stateName;
    data['country_name'] = countryName;
    data['class_name'] = className;
    data['section_name'] = sectionName;
    data['student_class_teacher_name'] = studentClassTeacherName;
    data['academic_year_name'] = academicYearName;
    data['class_last_studied_name'] = classLastStudiedName;
    data['admission_to_class_name'] = admissionToClassName;
    data['father_user_id'] = fatherUserId;
    data['mother_user_id'] = motherUserId;
    data['father_surname'] = fatherSurname;
    data['father_firstname'] = fatherFirstname;
    data['mother_surname'] = motherSurname;
    data['mother_firstname'] = motherFirstname;
    data['father_email'] = fatherEmail;
    data['mother_email'] = motherEmail;
    data['father_phone_number'] = fatherPhoneNumber;
    data['mother_phone_number'] = motherPhoneNumber;
    data['status'] = status;
    data['school_id'] = schoolId;
    data['school_name'] = schoolName;
    data['father_aadhar_number'] = fatherAadharNumber;
    data['father_aadhar_upload'] = fatherAadharUpload;
    data['mother_aadhar_number'] = motherAadharNumber;
    data['mother_aadhar_upload'] = motherAadharUpload;
    data['sibling1_id'] = sibling1Id;
    data['sibling2_id'] = sibling2Id;
    data['sibling3_id'] = sibling3Id;
    data['third_language'] = thirdLanguage;
    data['sibling1_name'] = sibling1Name;
    data['sibling2_name'] = sibling2Name;
    data['sibling3_name'] = sibling3Name;
    data['sibling1_date'] = sibling1Date;
    data['sibling1_phone'] = sibling1Phone;
    data['sibling2_date'] = sibling2Date;
    data['sibling2_phone'] = sibling2Phone;
    data['sibling3_date'] = sibling3Date;
    data['sibling3_phone'] = sibling3Phone;
    data['religion_name'] = religionName;
    return data;
  }
}
