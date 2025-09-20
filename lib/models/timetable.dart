import 'timeslot.dart';

class Timetable {
  final List<TimeSlot> timeSlots;
  final double fitness;

  Timetable({
    required this.timeSlots,
    required this.fitness,
  });

  List<Conflict> getConflicts() {
    final conflicts = <Conflict>[];

    for (int i = 0; i < timeSlots.length; i++) {
      for (int j = i + 1; j < timeSlots.length; j++) {
        final slot1 = timeSlots[i];
        final slot2 = timeSlots[j];

        if (slot1.day == slot2.day && slot1.period == slot2.period) {
          // Teacher conflict
          if (slot1.teacherId == slot2.teacherId) {
            conflicts.add(Conflict(
              type: ConflictType.teacher,
              timeSlot1: slot1,
              timeSlot2: slot2,
              description: 'Teacher double-booked',
            ));
          }

          // Room conflict
          if (slot1.roomId == slot2.roomId) {
            conflicts.add(Conflict(
              type: ConflictType.room,
              timeSlot1: slot1,
              timeSlot2: slot2,
              description: 'Room double-booked',
            ));
          }
        }
      }
    }

    return conflicts;
  }

  List<TimeSlot> getTimeSlotsForDay(int day) {
    return timeSlots.where((slot) => slot.day == day).toList()
      ..sort((a, b) => a.period.compareTo(b.period));
  }

  List<TimeSlot> getTimeSlotsForTeacher(String teacherId) {
    return timeSlots.where((slot) => slot.teacherId == teacherId).toList();
  }

  List<TimeSlot> getTimeSlotsForRoom(String roomId) {
    return timeSlots.where((slot) => slot.roomId == roomId).toList();
  }
}

enum ConflictType { teacher, room, capacity, equipment }

class Conflict {
  final ConflictType type;
  final TimeSlot timeSlot1;
  final TimeSlot timeSlot2;
  final String description;

  Conflict({
    required this.type,
    required this.timeSlot1,
    required this.timeSlot2,
    required this.description,
  });
}
