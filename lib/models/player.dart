class Player {
  const Player({
    this.id,
    required this.name,
    required this.rating,
  });

  final int? id;
  final String name;
  final int rating;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'rating': rating,
    };
  }

  factory Player.fromMap(Map<String, dynamic> map) {
    return Player(
      id: map['id'] as int?,
      name: map['name'] as String,
      rating: map['rating'] as int,
    );
  }

  Player copyWith({
    int? id,
    String? name,
    int? rating,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      rating: rating ?? this.rating,
    );
  }
}
