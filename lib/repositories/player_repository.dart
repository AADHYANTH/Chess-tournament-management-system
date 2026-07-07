import '../db/database_helper.dart';
import '../models/player.dart';

class PlayerRepository {
  PlayerRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<Player> add(Player player) async {
    final db = await _dbHelper.database;
    final id = await db.insert(DatabaseHelper.tablePlayers, player.toMap());
    return player.copyWith(id: id);
  }

  Future<List<Player>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tablePlayers,
      orderBy: 'name ASC',
    );
    return maps.map(Player.fromMap).toList();
  }

  Future<Player?> getById(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tablePlayers,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Player.fromMap(maps.first);
  }

  Future<void> update(Player player) async {
    final db = await _dbHelper.database;
    await db.update(
      DatabaseHelper.tablePlayers,
      player.toMap(),
      where: 'id = ?',
      whereArgs: [player.id],
    );
  }

  Future<void> delete(int id) async {
    final db = await _dbHelper.database;
    await db.delete(
      DatabaseHelper.tablePlayers,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
