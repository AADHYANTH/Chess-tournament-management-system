import '../db/database_helper.dart';
import '../models/player.dart';
import '../models/tournament.dart';
import 'package:sqflite/sqflite.dart';

class TournamentRepository {
  TournamentRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<Tournament> add(Tournament tournament) async {
    final db = await _dbHelper.database;
    final id = await db.insert(
      DatabaseHelper.tableTournaments,
      tournament.toMap(),
    );
    return tournament.copyWith(id: id);
  }

  Future<List<Tournament>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableTournaments,
      orderBy: 'date DESC, name ASC',
    );
    return maps.map(Tournament.fromMap).toList();
  }

  Future<Tournament?> getById(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableTournaments,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) {
      return null;
    }
    return Tournament.fromMap(maps.first);
  }

  Future<void> update(Tournament tournament) async {
    final db = await _dbHelper.database;
    await db.update(
      DatabaseHelper.tableTournaments,
      tournament.toMap(),
      where: 'id = ?',
      whereArgs: [tournament.id],
    );
  }

  Future<void> delete(int id) async {
    final db = await _dbHelper.database;
    await db.delete(
      DatabaseHelper.tableTournaments,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> addPlayerToTournament(int tournamentId, int playerId) async {
    final db = await _dbHelper.database;
    await db.insert(
      DatabaseHelper.tableTournamentPlayers,
      {
        'tournament_id': tournamentId,
        'player_id': playerId,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removePlayerFromTournament(int tournamentId, int playerId) async {
    final db = await _dbHelper.database;
    await db.delete(
      DatabaseHelper.tableTournamentPlayers,
      where: 'tournament_id = ? AND player_id = ?',
      whereArgs: [tournamentId, playerId],
    );
  }

  Future<List<Player>> getPlayersForTournament(int tournamentId) async {
    final db = await _dbHelper.database;
    final maps = await db.rawQuery(
      '''
      SELECT p.*
      FROM ${DatabaseHelper.tablePlayers} p
      INNER JOIN ${DatabaseHelper.tableTournamentPlayers} tp
        ON p.id = tp.player_id
      WHERE tp.tournament_id = ?
      ORDER BY p.name ASC
      ''',
      [tournamentId],
    );
    return maps.map(Player.fromMap).toList();
  }
}
