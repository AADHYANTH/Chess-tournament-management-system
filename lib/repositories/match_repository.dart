import '../db/database_helper.dart';
import '../models/chess_match.dart';

class MatchRepository {
  MatchRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<ChessMatch> insertMatch(ChessMatch match) async {
    final db = await _dbHelper.database;
    final id = await db.insert(DatabaseHelper.tableMatches, match.toMap());
    return match.copyWith(id: id);
  }

  Future<List<ChessMatch>> getMatchesForTournament(int tournamentId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableMatches,
      where: 'tournament_id = ?',
      whereArgs: [tournamentId],
      orderBy: 'round ASC, id ASC',
    );
    return maps.map(ChessMatch.fromMap).toList();
  }
}
