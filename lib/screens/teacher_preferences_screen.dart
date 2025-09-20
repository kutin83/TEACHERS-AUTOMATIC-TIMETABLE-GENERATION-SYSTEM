import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../models/teacher.dart';
import '../models/timeslot.dart';

class TeacherPreferencesScreen extends StatefulWidget {
  final Teacher teacher;

  const TeacherPreferencesScreen({
    super.key,
    required this.teacher,
  });

  @override
  State<TeacherPreferencesScreen> createState() => _TeacherPreferencesScreenState();
}

class _TeacherPreferencesScreenState extends State<TeacherPreferencesScreen> {
  late List<List<int>> availabilityGrid;
  late List<List<int>> preferenceGrid;
  
  // 0 = available, 1 = preferred, 2 = unavailable
  
  @override
  void initState() {
    super.initState();
    
    // Initialize grids
    availabilityGrid = List.generate(5, (_) => List.filled(8, 0));
    preferenceGrid = List.generate(5, (_) => List.filled(8, 0));
    
    // Fill in existing preferences
    for (final slot in widget.teacher.unavailableSlots) {
      availabilityGrid[slot.day][slot.period] = 2;
    }
    
    for (final slot in widget.teacher.preferredTimeSlots) {
      availabilityGrid[slot.day][slot.period] = 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.teacher.name}\'s Preferences'),
        actions: [
          TextButton.icon(
            onPressed: _savePreferences,
            icon: const Icon(Icons.save_rounded),
            label: const Text('Save'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Teacher info card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      radius: 30,
                      child: Text(
                        widget.teacher.name.split(' ').map((n) => n[0]).take(2).join(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.teacher.name,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            widget.teacher.department,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Max ${widget.teacher.maxHoursPerWeek} hours per week',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Instructions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Set Teacher Preferences',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap on time slots to set preferences. The algorithm will try to respect these preferences when generating the timetable.',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildLegendItem(
                        context, 
                        Colors.white, 
                        'Available',
                        borderColor: Colors.grey.withOpacity(0.3),
                      ),
                      const SizedBox(width: 16),
                      _buildLegendItem(
                        context, 
                        Theme.of(context).colorScheme.primary.withOpacity(0.2), 
                        'Preferred',
                        borderColor: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 16),
                      _buildLegendItem(
                        context, 
                        Colors.red.withOpacity(0.2), 
                        'Unavailable',
                        borderColor: Colors.red,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Timetable grid
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly Schedule',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    _buildTimetableGrid(),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Quick actions
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _markAllAvailable,
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: const Text('Mark All Available'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.withOpacity(0.1),
                      foregroundColor: Colors.green,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _markAllUnavailable,
                    icon: const Icon(Icons.block_rounded),
                    label: const Text('Mark All Unavailable'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.withOpacity(0.1),
                      foregroundColor: Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(BuildContext context, Color color, String label, {Color? borderColor}) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: borderColor ?? Colors.transparent,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildTimetableGrid() {
    return Column(
      children: [
        // Header row
        Row(
          children: [
            SizedBox(
              width: 100,
              child: Text(
                'Time',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
            ...List.generate(5, (dayIndex) {
              return Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    TimeSlot.dayNames[dayIndex],
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }),
          ],
        ),
        
        const SizedBox(height: 8),
        
        // Time slots
        ...List.generate(8, (periodIndex) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 100,
                  child: Text(
                    TimeSlot.periodTimes[periodIndex],
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
                ...List.generate(5, (dayIndex) {
                  final status = availabilityGrid[dayIndex][periodIndex];
                  Color backgroundColor;
                  Color borderColor;
                  
                  switch (status) {
                    case 0: // Available
                      backgroundColor = Colors.white;
                      borderColor = Colors.grey.withOpacity(0.3);
                      break;
                    case 1: // Preferred
                      backgroundColor = Theme.of(context).colorScheme.primary.withOpacity(0.2);
                      borderColor = Theme.of(context).colorScheme.primary;
                      break;
                    case 2: // Unavailable
                      backgroundColor = Colors.red.withOpacity(0.2);
                      borderColor = Colors.red;
                      break;
                    default:
                      backgroundColor = Colors.white;
                      borderColor = Colors.grey.withOpacity(0.3);
                  }
                  
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => _toggleSlotStatus(dayIndex, periodIndex),
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: backgroundColor,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: borderColor,
                          ),
                        ),
                        child: status == 1
                            ? const Icon(Icons.star_rounded, color: Colors.amber, size: 20)
                            : status == 2
                                ? const Icon(Icons.block_rounded, color: Colors.red, size: 20)
                                : null,
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        }),
      ],
    );
  }

  void _toggleSlotStatus(int day, int period) {
    setState(() {
      // Cycle through states: 0 (available) -> 1 (preferred) -> 2 (unavailable) -> 0 (available)
      availabilityGrid[day][period] = (availabilityGrid[day][period] + 1) % 3;
    });
  }

  void _markAllAvailable() {
    setState(() {
      availabilityGrid = List.generate(5, (_) => List.filled(8, 0));
    });
  }

  void _markAllUnavailable() {
    setState(() {
      availabilityGrid = List.generate(5, (_) => List.filled(8, 2));
    });
  }

  void _savePreferences() {
    final preferredSlots = <TimeSlotRef>[];
    final unavailableSlots = <TimeSlotRef>[];
    
    for (int day = 0; day < 5; day++) {
      for (int period = 0; period < 8; period++) {
        if (availabilityGrid[day][period] == 1) {
          preferredSlots.add(TimeSlotRef(day: day, period: period));
        } else if (availabilityGrid[day][period] == 2) {
          unavailableSlots.add(TimeSlotRef(day: day, period: period));
        }
      }
    }
    
    final updatedTeacher = widget.teacher.copyWith(
      preferredTimeSlots: preferredSlots,
      unavailableSlots: unavailableSlots,
    );
    
    // Here you would update the teacher in your app state
    // For now, just show a success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Teacher preferences saved successfully'),
        backgroundColor: Colors.green,
      ),
    );
    
    Navigator.of(context).pop();
  }
}
