class EventResponse {
  int? holidayId;
  String? holidayName;
  String? holidayDate;
  int? schoolId;
  String? schoolName;

  EventResponse({
    this.holidayId,
    this.holidayName,
    this.holidayDate,
    this.schoolId,
    this.schoolName,
  });

  factory EventResponse.fromJson(Map<String, dynamic> json) {
    return EventResponse(
      holidayId: json['holiday_id'],
      holidayName: json['holiday_name'],
      holidayDate: json['holiday_date'],
      schoolId: json['school_id'],
      schoolName: json['school_name'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['holiday_id'] = holidayId;
    data['holiday_name'] = holidayName;
    data['holiday_date'] = holidayDate;
    data['school_id'] = schoolId;
    data['school_name'] = schoolName;
    return data;
  }
}
