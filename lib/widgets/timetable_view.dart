import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/timetable.dart';
import '../models/timeslot.dart';
import '../models/app_state.dart';

class TimetableView extends StatefulWidget {
  final Timetable timetable;
  final String? selectedTeacherId;
  final String? selectedRoomId;

  const TimetableView({
    super.key,
    required this.timetable,
    this.selectedTeacherId,
    this.selectedRoomId,
  });

  @override
  State<TimetableView> createState() => _TimetableViewState();
}

class _TimetableViewState extends State<TimetableView> {
  int selectedDay = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Day selector
        Container(
          height: 48,
          margin: const EdgeInsets.only(bottom: 16),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: TimeSlot.dayNames.length,
            itemBuilder: (context, index) {
              final isSelected = selectedDay == index;
              return Container(
                margin: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    TimeSlot.dayNames[index],
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        selectedDay = index;
                      });
                    }
                  },
                  selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                  checkmarkColor: Theme.of(context).colorScheme.primary,
                ),
              );
            },
          ),
        ),

        // Timetable grid
        Expanded(
          child: _buildTimetableGrid(),
        ),
      ],
    );
  }

  Widget _buildTimetableGrid() {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        final daySlots = widget.timetable.getTimeSlotsForDay(selectedDay);
        
        // Filter slots if teacher or room is selected
        final filteredSlots = daySlots.where((slot) {
          if (widget.selectedTeacherId != null && slot.teacherId != widget.selectedTeacherId) {
            return false;
          }
          if (widget.selectedRoomId != null && slot.roomId != widget.selectedRoomId) {
            return false;
          }
          return true;
        }).toList();

        if (filteredSlots.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.event_busy_rounded,
                  size: 48,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'No classes scheduled for ${TimeSlot.dayNames[selectedDay]}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: TimeSlot.periodTimes.length,
          itemBuilder: (context, periodIndex) {
            final slotsForPeriod = filteredSlots
                .where((slot) => slot.period == periodIndex)
                .toList();

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  // Time label
                  SizedBox(
                    width: 80,
                    child: Text(
                      TimeSlot.periodTimes[periodIndex],
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                          ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Slots
                  Expanded(
                    child: slotsForPeriod.isEmpty
                        ? Container(
                            height: 60,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'Free',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                                    ),
                              ),
                            ),
                          )
                        : Wrap(
                            spacing: 8,
                            children: slotsForPeriod
                                .map((slot) => _buildTimeSlotCard(context, slot, appState))
                                .toList(),
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTimeSlotCard(BuildContext context, TimeSlot slot, AppState appState) {
    final course = appState.courses.firstWhere(
      (c) => c.id == slot.courseId,
      orElse: () => throw Exception('Course not found'),
    );
    final teacher = appState.teachers.firstWhere(
      (t) => t.id == slot.teacherId,
      orElse: () => throw Exception('Teacher not found'),
    );
    final room = appState.rooms.firstWhere(
      (r) => r.id == slot.roomId,
      orElse: () => throw Exception('Room not found'),
    );

    // Check for conflicts
    final conflicts = widget.timetable.getConflicts()
        .where((conflict) => 
            conflict.timeSlot1.id == slot.id || 
            conflict.timeSlot2.id == slot.id)
        .toList();

    final hasConflict = conflicts.isNotEmpty;

    return Container(
      width: 280,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: hasConflict
              ? [Colors.red.shade400, Colors.red.shade500]
              : [
                  Theme.of(context).colorScheme.primary.withOpacity(0.8),
                  Theme.of(context).colorScheme.primary,
                ],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: (hasConflict ? Colors.red : Theme.of(context).colorScheme.primary)
                .withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  course.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              if (hasConflict)
                const Icon(
                  Icons.warning_rounded,
                  color: Colors.white,
                  size: 16,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            course.code,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.person_rounded,
                color: Colors.white.withOpacity(0.8),
                size: 14,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  teacher.name,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Icon(
                Icons.meeting_room_rounded,
                color: Colors.white.withOpacity(0.8),
                size: 14,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  room.name,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
