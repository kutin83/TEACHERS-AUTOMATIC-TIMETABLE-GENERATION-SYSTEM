import 'package:flutter/foundation.dart';
import 'teacher.dart';
import 'course.dart';
import 'room.dart';
import 'timetable.dart';
import '../algorithms/genetic_algorithm.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class AppState extends ChangeNotifier {
  List<Teacher> _teachers = [];
  List<Course> _courses = [];
  List<Room> _rooms = [];
  Timetable? _currentTimetable;
  bool _isGenerating = false;
  double _generationProgress = 0.0;
  int _currentGeneration = 0;
  double _bestFitness = 0.0;
  List<String> _recentChanges = [];

  // Getters
  List<Teacher> get teachers => _teachers;
  List<Course> get courses => _courses;
  List<Room> get rooms => _rooms;
  Timetable? get currentTimetable => _currentTimetable;
  bool get isGenerating => _isGenerating;
  double get generationProgress => _generationProgress;
  int get currentGeneration => _currentGeneration;
  double get bestFitness => _bestFitness;
  List<String> get recentChanges => _recentChanges;

  AppState() {
    _loadData();
  }

  void addTeacher(Teacher teacher) {
    _teachers.add(teacher);
    _addRecentChange('Added teacher: ${teacher.name}');
    _saveData();
    notifyListeners();
  }

  void addCourse(Course course) {
    _courses.add(course);
    _addRecentChange('Added course: ${course.name}');
    _saveData();
    notifyListeners();
  }

  void addRoom(Room room) {
    _rooms.add(room);
    _addRecentChange('Added room: ${room.name}');
    _saveData();
    notifyListeners();
  }

  void updateTeacher(Teacher updatedTeacher) {
    final index = _teachers.indexWhere((t) => t.id == updatedTeacher.id);
    if (index != -1) {
      _teachers[index] = updatedTeacher;
      _addRecentChange('Updated teacher: ${updatedTeacher.name}');
      _saveData();
      notifyListeners();
    }
  }

  void updateCourse(Course updatedCourse) {
    final index = _courses.indexWhere((c) => c.id == updatedCourse.id);
    if (index != -1) {
      _courses[index] = updatedCourse;
      _addRecentChange('Updated course: ${updatedCourse.name}');
      _saveData();
      notifyListeners();
    }
  }

  void updateRoom(Room updatedRoom) {
    final index = _rooms.indexWhere((r) => r.id == updatedRoom.id);
    if (index != -1) {
      _rooms[index] = updatedRoom;
      _addRecentChange('Updated room: ${updatedRoom.name}');
      _saveData();
      notifyListeners();
    }
  }

  void removeTeacher(String id) {
    _teachers.removeWhere((teacher) => teacher.id == id);
    _addRecentChange('Removed teacher');
    _saveData();
    notifyListeners();
  }

  void removeCourse(String id) {
    _courses.removeWhere((course) => course.id == id);
    _addRecentChange('Removed course');
    _saveData();
    notifyListeners();
  }

  void removeRoom(String id) {
    _rooms.removeWhere((room) => room.id == id);
    _addRecentChange('Removed room');
    _saveData();
    notifyListeners();
  }

  Future<void> generateTimetable() async {
    // Check if we have the minimum required data
    if (_teachers.isEmpty) {
      _addRecentChange('Cannot generate timetable: No teachers added');
      notifyListeners();
      return;
    }
    
    if (_courses.isEmpty) {
      _addRecentChange('Cannot generate timetable: No courses added');
      notifyListeners();
      return;
    }
    
    if (_rooms.isEmpty) {
      _addRecentChange('Cannot generate timetable: No rooms added');
      notifyListeners();
      return;
    }

    // Validate that courses have valid teachers
    final invalidCourses = _courses.where((course) => 
      !_teachers.any((teacher) => teacher.id == course.teacherId)
    ).toList();
    
    if (invalidCourses.isNotEmpty) {
      _addRecentChange('Cannot generate timetable: Some courses have invalid teachers');
      notifyListeners();
      return;
    }

    // Check if rooms can accommodate courses
    final roomCapacityIssues = _courses.where((course) => 
      !_rooms.any((room) => 
        room.type == course.roomType && room.canAccommodate(course.studentCount)
      )
    ).toList();
    
    if (roomCapacityIssues.isNotEmpty) {
      _addRecentChange('Cannot generate timetable: Some courses cannot be accommodated in available rooms');
      notifyListeners();
      return;
    }

    _isGenerating = true;
    _generationProgress = 0.0;
    _currentGeneration = 0;
    _bestFitness = 0.0;
    _addRecentChange('Starting timetable generation...');
    notifyListeners();

    final algorithm = GeneticAlgorithm(
      teachers: _teachers,
      courses: _courses,
      rooms: _rooms,
    );

    await algorithm.generateTimetable(
      onProgress: (generation, fitness, progress) {
        _currentGeneration = generation;
        _bestFitness = fitness;
        _generationProgress = progress;
        notifyListeners();
      },
    );

    _currentTimetable = algorithm.bestTimetable;
    _isGenerating = false;
    _addRecentChange('Generated new timetable with fitness: ${_bestFitness.toStringAsFixed(1)}');
    notifyListeners();
  }

  // Data persistence methods
  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load teachers
      final teachersJson = prefs.getString('teachers');
      if (teachersJson != null) {
        final teachersList = jsonDecode(teachersJson) as List;
        _teachers = teachersList.map((json) => Teacher.fromJson(json)).toList();
      }

      // Load courses
      final coursesJson = prefs.getString('courses');
      if (coursesJson != null) {
        final coursesList = jsonDecode(coursesJson) as List;
        _courses = coursesList.map((json) => Course.fromJson(json)).toList();
      }

      // Load rooms
      final roomsJson = prefs.getString('rooms');
      if (roomsJson != null) {
        final roomsList = jsonDecode(roomsJson) as List;
        _rooms = roomsList.map((json) => Room.fromJson(json)).toList();
      }

      // Load recent changes
      final changesJson = prefs.getString('recent_changes');
      if (changesJson != null) {
        final changesList = jsonDecode(changesJson) as List;
        _recentChanges = changesList.cast<String>();
      }

      if (_teachers.isEmpty && _courses.isEmpty && _rooms.isEmpty) {
        _addRecentChange('Application started - Add your data to begin');
      } else {
        _addRecentChange('Data loaded successfully');
      }

      notifyListeners();
    } catch (e) {
      _addRecentChange('Error loading data: $e');
      notifyListeners();
    }
  }

  Future<void> _saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Save teachers
      final teachersJson = jsonEncode(_teachers.map((t) => t.toJson()).toList());
      await prefs.setString('teachers', teachersJson);

      // Save courses
      final coursesJson = jsonEncode(_courses.map((c) => c.toJson()).toList());
      await prefs.setString('courses', coursesJson);

      // Save rooms
      final roomsJson = jsonEncode(_rooms.map((r) => r.toJson()).toList());
      await prefs.setString('rooms', roomsJson);

      // Save recent changes
      final changesJson = jsonEncode(_recentChanges);
      await prefs.setString('recent_changes', changesJson);
    } catch (e) {
      _addRecentChange('Error saving data: $e');
    }
  }

  Future<void> clearAllData() async {
    _teachers.clear();
    _courses.clear();
    _rooms.clear();
    _currentTimetable = null;
    _recentChanges.clear();

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    _addRecentChange('All data cleared');
    notifyListeners();
  }

  void _addRecentChange(String change) {
    _recentChanges.insert(0, '${DateTime.now().toString().substring(11, 19)}: $change');
    if (_recentChanges.length > 10) {
      _recentChanges.removeLast();
    }
  }

  int get totalConflicts {
    if (_currentTimetable == null) return 0;
    return _currentTimetable!.getConflicts().length;
  }

  int get totalScheduledHours {
    if (_currentTimetable == null) return 0;
    return _currentTimetable!.timeSlots.length;
  }

  double get utilizationRate {
    if (_currentTimetable == null || _rooms.isEmpty) return 0.0;
    final totalSlots = 5 * 8 * _rooms.length; // 5 days, 8 periods, all rooms
    return (_currentTimetable!.timeSlots.length / totalSlots) * 100;
  }

  // Add a method to check if timetable generation is possible
  bool canGenerateTimetable() {
    return _teachers.isNotEmpty && _courses.isNotEmpty && _rooms.isNotEmpty;
  }

  // Add a method to get generation requirements
  Map<String, dynamic> getGenerationRequirements() {
    return {
      'hasTeachers': _teachers.isNotEmpty,
      'hasCourses': _courses.isNotEmpty,
      'hasRooms': _rooms.isNotEmpty,
      'teachersCount': _teachers.length,
      'coursesCount': _courses.length,
      'roomsCount': _rooms.length,
      'missingRequirements': [
        if (_teachers.isEmpty) 'Add at least one teacher',
        if (_courses.isEmpty) 'Add at least one course',
        if (_rooms.isEmpty) 'Add at least one room',
      ],
    };
  }
}
