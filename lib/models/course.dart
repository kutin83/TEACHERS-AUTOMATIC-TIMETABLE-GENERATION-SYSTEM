class Course {
  final String id;
  final String name;
  final String code;
  final String teacherId;
  final int hoursPerWeek;
  final int studentCount;
  final String roomType;
  final List<String> requiredEquipment;

  Course({
    required this.id,
    required this.name,
    required this.code,
    required this.teacherId,
    required this.hoursPerWeek,
    required this.studentCount,
    required this.roomType,
    this.requiredEquipment = const [],
  });

  Course copyWith({
    String? name,
    String? code,
    String? teacherId,
    int? hoursPerWeek,
    int? studentCount,
    String? roomType,
    List<String>? requiredEquipment,
  }) {
    return Course(
      id: id,
      name: name ?? this.name,
      code: code ?? this.code,
      teacherId: teacherId ?? this.teacherId,
      hoursPerWeek: hoursPerWeek ?? this.hoursPerWeek,
      studentCount: studentCount ?? this.studentCount,
      roomType: roomType ?? this.roomType,
      requiredEquipment: requiredEquipment ?? this.requiredEquipment,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'teacherId': teacherId,
      'hoursPerWeek': hoursPerWeek,
      'studentCount': studentCount,
      'roomType': roomType,
      'requiredEquipment': requiredEquipment,
    };
  }

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      teacherId: json['teacherId'],
      hoursPerWeek: json['hoursPerWeek'],
      studentCount: json['studentCount'],
      roomType: json['roomType'],
      requiredEquipment: List<String>.from(json['requiredEquipment'] ?? []),
    );
  }
}
