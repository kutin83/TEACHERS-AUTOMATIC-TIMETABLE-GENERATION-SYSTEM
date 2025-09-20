class Room {
  final String id;
  final String name;
  final int capacity;
  final String type;
  final List<String> equipment;

  Room({
    required this.id,
    required this.name,
    required this.capacity,
    required this.type,
    required this.equipment,
  });

  Room copyWith({
    String? name,
    int? capacity,
    String? type,
    List<String>? equipment,
  }) {
    return Room(
      id: id,
      name: name ?? this.name,
      capacity: capacity ?? this.capacity,
      type: type ?? this.type,
      equipment: equipment ?? this.equipment,
    );
  }

  bool canAccommodate(int studentCount) {
    return capacity >= studentCount;
  }

  bool hasEquipment(String equipment) {
    return this.equipment.contains(equipment);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'capacity': capacity,
      'type': type,
      'equipment': equipment,
    };
  }

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'],
      name: json['name'],
      capacity: json['capacity'],
      type: json['type'],
      equipment: List<String>.from(json['equipment']),
    );
  }
}
