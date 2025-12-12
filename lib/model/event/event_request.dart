class EventRequest {
  String? action;
  int? holidayId;
  String? holidayName;
  String? holidayDate;
  int? schoolId;

  EventRequest({
    this.action,
    this.holidayId,
    this.holidayName,
    this.holidayDate,
    this.schoolId,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['action'] = action;
    data['holiday_id'] = holidayId;
    data['holiday_name'] = holidayName;
    data['holiday_date'] = holidayDate;
    data['school_id'] = schoolId;
    return data;
  }
}
