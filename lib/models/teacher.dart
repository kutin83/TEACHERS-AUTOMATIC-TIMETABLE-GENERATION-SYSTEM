class Teacher {
  final String id;
  final String name;
  final String department;
  final String email;
  final List<String> subjects;
  final int maxHoursPerWeek;
  final List<TimeSlotRef> preferredTimeSlots;
  final List<TimeSlotRef> unavailableSlots;

  Teacher({
    required this.id,
    required this.name,
    required this.department,
    required this.email,
    required this.subjects,
    required this.maxHoursPerWeek,
    required this.preferredTimeSlots,
    required this.unavailableSlots,
  });

  Teacher copyWith({
    String? name,
    String? department,
    String? email,
    List<String>? subjects,
    int? maxHoursPerWeek,
    List<TimeSlotRef>? preferredTimeSlots,
    List<TimeSlotRef>? unavailableSlots,
  }) {
    return Teacher(
      id: id,
      name: name ?? this.name,
      department: department ?? this.department,
      email: email ?? this.email,
      subjects: subjects ?? this.subjects,
      maxHoursPerWeek: maxHoursPerWeek ?? this.maxHoursPerWeek,
      preferredTimeSlots: preferredTimeSlots ?? this.preferredTimeSlots,
      unavailableSlots: unavailableSlots ?? this.unavailableSlots,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'department': department,
      'email': email,
      'subjects': subjects,
      'maxHoursPerWeek': maxHoursPerWeek,
      'preferredTimeSlots': preferredTimeSlots.map((slot) => {
        'day': slot.day,
        'period': slot.period,
      }).toList(),
      'unavailableSlots': unavailableSlots.map((slot) => {
        'day': slot.day,
        'period': slot.period,
      }).toList(),
    };
  }

  factory Teacher.fromJson(Map<String, dynamic> json) {
    return Teacher(
      id: json['id'],
      name: json['name'],
      department: json['department'],
      email: json['email'],
      subjects: List<String>.from(json['subjects']),
      maxHoursPerWeek: json['maxHoursPerWeek'],
      preferredTimeSlots: (json['preferredTimeSlots'] as List)
          .map((slot) => TimeSlotRef(day: slot['day'], period: slot['period']))
          .toList(),
      unavailableSlots: (json['unavailableSlots'] as List)
          .map((slot) => TimeSlotRef(day: slot['day'], period: slot['period']))
          .toList(),
    );
  }
}

class TimeSlotRef {
  final int day; // 0-4 (Monday-Friday)
  final int period; // 0-7 (8 periods per day)

  TimeSlotRef({required this.day, required this.period});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimeSlotRef && runtimeType == other.runtimeType && day == other.day && period == other.period;

  @override
  int get hashCode => day.hashCode ^ period.hashCode;
}
