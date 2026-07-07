class Tournament {
  const Tournament({
    this.id,
    required this.name,
    required this.date,
    required this.status,
  });

  final int? id;
  final String name;
  final DateTime date;
  final String status;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'date': date.toIso8601String(),
      'status': status,
    };
  }

  factory Tournament.fromMap(Map<String, dynamic> map) {
    return Tournament(
      id: map['id'] as int?,
      name: map['name'] as String,
      date: DateTime.parse(map['date'] as String),
      status: map['status'] as String,
    );
  }

  Tournament copyWith({
    int? id,
    String? name,
    DateTime? date,
    String? status,
  }) {
    return Tournament(
      id: id ?? this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      status: status ?? this.status,
    );
  }
}
