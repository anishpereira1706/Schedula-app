class ScheduleStructure {
  final int? id;
  final String name;
  final String collegeName;
  final String scheduleTitle;
  final String dateRange;
  final String startTime;
  final int periodCount;
  final int lunchAfterPeriod;
  final String leftFooter;
  final String rightFooter;

  ScheduleStructure({
    this.id,
    this.name = "Default",
    required this.collegeName,
    required this.scheduleTitle,
    required this.dateRange,
    required this.startTime,
    required this.periodCount,
    required this.lunchAfterPeriod,
    this.leftFooter = "CLASS COORDINATOR",
    this.rightFooter = "PRINCIPAL",
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'college_name': collegeName,
      'schedule_title': scheduleTitle,
      'date_range': dateRange,
      'start_time': startTime,
      'period_count': periodCount,
      'lunch_after_period': lunchAfterPeriod,
      'left_footer': leftFooter,
      'right_footer': rightFooter,
    };
  }
}