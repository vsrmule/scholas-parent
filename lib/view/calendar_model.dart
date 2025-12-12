class CalendarModel {
  final DateTime date;
  final bool isSelected;
  final bool isToday;

  CalendarModel({
    required this.date,
    this.isSelected = false,
    this.isToday = false,
  });
}
