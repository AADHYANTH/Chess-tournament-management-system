class ChessMatch {
  const ChessMatch({
    this.id,
    required this.tournamentId,
    required this.player1Id,
    this.player2Id,
    this.winnerId,
    required this.round,
  });

  final int? id;
  final int tournamentId;
  final int player1Id;
  final int? player2Id;
  final int? winnerId;
  final int round;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'tournament_id': tournamentId,
      'player1_id': player1Id,
      'player2_id': player2Id,
      'winner_id': winnerId,
      'round': round,
    };
  }

  factory ChessMatch.fromMap(Map<String, dynamic> map) {
    return ChessMatch(
      id: map['id'] as int?,
      tournamentId: map['tournament_id'] as int,
      player1Id: map['player1_id'] as int,
      player2Id: map['player2_id'] as int?,
      winnerId: map['winner_id'] as int?,
      round: map['round'] as int,
    );
  }

  ChessMatch copyWith({
    int? id,
    int? tournamentId,
    int? player1Id,
    Object? player2Id = _unset,
    Object? winnerId = _unset,
    int? round,
  }) {
    return ChessMatch(
      id: id ?? this.id,
      tournamentId: tournamentId ?? this.tournamentId,
      player1Id: player1Id ?? this.player1Id,
      player2Id:
          identical(player2Id, _unset) ? this.player2Id : player2Id as int?,
      winnerId: identical(winnerId, _unset) ? this.winnerId : winnerId as int?,
      round: round ?? this.round,
    );
  }
}

const _unset = Object();
