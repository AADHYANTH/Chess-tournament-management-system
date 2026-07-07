import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _databaseName = 'chess_tournament.db';
  static const _databaseVersion = 1;

  static const tablePlayers = 'players';
  static const tableTournaments = 'tournaments';
  static const tableTournamentPlayers = 'tournament_players';
  static const tableMatches = 'matches';

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tablePlayers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        rating INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableTournaments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        date TEXT NOT NULL,
        status TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableTournamentPlayers (
        tournament_id INTEGER NOT NULL,
        player_id INTEGER NOT NULL,
        PRIMARY KEY (tournament_id, player_id),
        FOREIGN KEY (tournament_id) REFERENCES $tableTournaments (id) ON DELETE CASCADE,
        FOREIGN KEY (player_id) REFERENCES $tablePlayers (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableMatches (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tournament_id INTEGER NOT NULL,
        player1_id INTEGER NOT NULL,
        player2_id INTEGER,
        winner_id INTEGER,
        round INTEGER NOT NULL,
        FOREIGN KEY (tournament_id) REFERENCES $tableTournaments (id) ON DELETE CASCADE,
        FOREIGN KEY (player1_id) REFERENCES $tablePlayers (id),
        FOREIGN KEY (player2_id) REFERENCES $tablePlayers (id),
        FOREIGN KEY (winner_id) REFERENCES $tablePlayers (id)
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle schema migrations here.
  }
}
