import 'teacher.dart';

class TimeSlot {
  final String id;
  final int day; // 0-4 (Monday-Friday)
  final int period; // 0-7 (8 periods per day)
  final String courseId;
  final String teacherId;
  final String roomId;

  TimeSlot({
    required this.id,
    required this.day,
    required this.period,
    required this.courseId,
    required this.teacherId,
    required this.roomId,
  });

  static const List<String> dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
  static const List<String> periodTimes = [
    '8:00-9:00',
    '9:00-10:00',
    '10:00-11:00',
    '11:00-12:00',
    '12:00-1:00',
    '1:00-2:00',
    '2:00-3:00',
    '3:00-4:00',
  ];

  String get dayName => dayNames[day];
  String get periodTime => periodTimes[period];

  TimeSlotRef get reference => TimeSlotRef(day: day, period: period);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimeSlot &&
          runtimeType == other.runtimeType &&
          day == other.day &&
          period == other.period &&
          courseId == other.courseId &&
          teacherId == other.teacherId &&
          roomId == other.roomId;

  @override
  int get hashCode => day.hashCode ^ period.hashCode ^ courseId.hashCode ^ teacherId.hashCode ^ roomId.hashCode;
}
