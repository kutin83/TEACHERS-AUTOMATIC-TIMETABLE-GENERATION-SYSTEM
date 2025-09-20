import 'dart:math';
import 'dart:math' as math;
import '../models/teacher.dart';
import '../models/course.dart';
import '../models/room.dart';
import '../models/timeslot.dart';
import '../models/timetable.dart';

class GeneticAlgorithm {
  final List<Teacher> teachers;
  final List<Course> courses;
  final List<Room> rooms;

  static const int populationSize = 50;
  static const double mutationRate = 0.1;
  static const double crossoverRate = 0.8;
  static const int maxGenerations = 100;
  static const int daysPerWeek = 5;
  static const int periodsPerDay = 8;

  List<Timetable> population = [];
  Timetable? bestTimetable;
  final Random random = Random();

  GeneticAlgorithm({
    required this.teachers,
    required this.courses,
    required this.rooms,
  });

  Future<void> generateTimetable({
    required Function(int generation, double fitness, double progress) onProgress,
  }) async {
    initializePopulation();

    for (int generation = 0; generation < maxGenerations; generation++) {
      evaluatePopulation();
      
      // Update best timetable
      population.sort((a, b) => b.fitness.compareTo(a.fitness));
      bestTimetable = population.first;

      final progress = (generation + 1) / maxGenerations;
      onProgress(generation + 1, bestTimetable!.fitness, progress);

      if (bestTimetable!.fitness >= 95.0) {
        break; // Good enough solution found
      }

      // Create next generation
      final newPopulation = <Timetable>[];
      
      // Elitism - keep best 10%
      final eliteCount = (populationSize * 0.1).round();
      newPopulation.addAll(population.take(eliteCount));

      // Generate rest through crossover and mutation
      while (newPopulation.length < populationSize) {
        final parent1 = tournamentSelection();
        final parent2 = tournamentSelection();
        
        final children = crossover(parent1, parent2);
        for (final child in children) {
          if (newPopulation.length < populationSize) {
            newPopulation.add(mutate(child));
          }
        }
      }

      population = newPopulation;
      
      // Small delay to allow UI updates
      await Future.delayed(const Duration(milliseconds: 50));
    }
  }

  void initializePopulation() {
    population.clear();
    for (int i = 0; i < populationSize; i++) {
      population.add(createRandomTimetable());
    }
  }

  Timetable createRandomTimetable() {
    final timeSlots = <TimeSlot>[];

    for (final course in courses) {
      final suitableRooms = rooms.where((room) => 
        room.type == course.roomType && 
        room.canAccommodate(course.studentCount)
      ).toList();

      if (suitableRooms.isEmpty) continue;

      for (int hour = 0; hour < course.hoursPerWeek; hour++) {
        final day = random.nextInt(daysPerWeek);
        final period = random.nextInt(periodsPerDay);
        final room = suitableRooms[random.nextInt(suitableRooms.length)];

        timeSlots.add(TimeSlot(
          id: '${course.id}_$hour',
          day: day,
          period: period,
          courseId: course.id,
          teacherId: course.teacherId,
          roomId: room.id,
        ));
      }
    }

    return Timetable(
      timeSlots: timeSlots,
      fitness: 0.0, // Will be calculated in evaluation
    );
  }

  void evaluatePopulation() {
    for (int i = 0; i < population.length; i++) {
      population[i] = Timetable(
        timeSlots: population[i].timeSlots,
        fitness: calculateFitness(population[i]),
      );
    }
  }

  double calculateFitness(Timetable timetable) {
    double fitness = 100.0;
    final conflicts = timetable.getConflicts();

    // Penalize conflicts
    for (final conflict in conflicts) {
      switch (conflict.type) {
        case ConflictType.teacher:
          fitness -= 15.0;
          break;
        case ConflictType.room:
          fitness -= 10.0;
          break;
        case ConflictType.capacity:
          fitness -= 5.0;
          break;
        case ConflictType.equipment:
          fitness -= 3.0;
          break;
      }
    }

    // Check teacher availability and preferences
    for (final slot in timetable.timeSlots) {
      final teacher = teachers.firstWhere((t) => t.id == slot.teacherId);
      
      // Check if teacher is unavailable
      if (teacher.unavailableSlots.any((unavailable) => 
          unavailable.day == slot.day && unavailable.period == slot.period)) {
        fitness -= 20.0;
      }

      // Bonus for preferred time slots
      if (teacher.preferredTimeSlots.any((preferred) => 
          preferred.day == slot.day && preferred.period == slot.period)) {
        fitness += 2.0;
      }
    }

    // Check teacher workload
    for (final teacher in teachers) {
      final teacherSlots = timetable.getTimeSlotsForTeacher(teacher.id);
      if (teacherSlots.length > teacher.maxHoursPerWeek) {
        fitness -= (teacherSlots.length - teacher.maxHoursPerWeek) * 5.0;
      }
    }

    return math.max(0.0, fitness);
  }

  Timetable tournamentSelection() {
    const tournamentSize = 3;
    final tournament = <Timetable>[];

    for (int i = 0; i < tournamentSize; i++) {
      tournament.add(population[random.nextInt(population.length)]);
    }

    tournament.sort((a, b) => b.fitness.compareTo(a.fitness));
    return tournament.first;
  }

  List<Timetable> crossover(Timetable parent1, Timetable parent2) {
    if (random.nextDouble() > crossoverRate) {
      return [parent1, parent2];
    }

    final crossoverPoint = random.nextInt(parent1.timeSlots.length);
    
    final child1Slots = [
      ...parent1.timeSlots.take(crossoverPoint),
      ...parent2.timeSlots.skip(crossoverPoint),
    ];

    final child2Slots = [
      ...parent2.timeSlots.take(crossoverPoint),
      ...parent1.timeSlots.skip(crossoverPoint),
    ];

    return [
      Timetable(timeSlots: child1Slots, fitness: 0.0),
      Timetable(timeSlots: child2Slots, fitness: 0.0),
    ];
  }

  Timetable mutate(Timetable timetable) {
    final mutatedSlots = timetable.timeSlots.map((slot) {
      if (random.nextDouble() < mutationRate) {
        final course = courses.firstWhere((c) => c.id == slot.courseId);
        final suitableRooms = rooms.where((room) => 
          room.type == course.roomType && 
          room.canAccommodate(course.studentCount)
        ).toList();

        if (suitableRooms.isNotEmpty) {
          return TimeSlot(
            id: slot.id,
            day: random.nextInt(daysPerWeek),
            period: random.nextInt(periodsPerDay),
            courseId: slot.courseId,
            teacherId: slot.teacherId,
            roomId: suitableRooms[random.nextInt(suitableRooms.length)].id,
          );
        }
      }
      return slot;
    }).toList();

    return Timetable(timeSlots: mutatedSlots, fitness: 0.0);
  }
}
