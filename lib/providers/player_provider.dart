import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/player.dart';
import '../repositories/player_repository.dart';
import 'database_provider.dart';

final playerRepositoryProvider = Provider<PlayerRepository>((ref) {
  return PlayerRepository(ref.watch(databaseHelperProvider));
});

class PlayerNotifier extends StateNotifier<List<Player>> {
  PlayerNotifier(this._repository) : super(const []) {
    loadPlayers();
  }

  final PlayerRepository _repository;

  Future<void> loadPlayers() async {
    state = await _repository.getAll();
  }

  Future<void> addPlayer(Player player) async {
    await _repository.add(player);
    await loadPlayers();
  }

  Future<void> updatePlayer(Player player) async {
    await _repository.update(player);
    await loadPlayers();
  }

  Future<void> deletePlayer(int id) async {
    await _repository.delete(id);
    await loadPlayers();
  }
}

final playerProvider =
    StateNotifierProvider<PlayerNotifier, List<Player>>((ref) {
  return PlayerNotifier(ref.watch(playerRepositoryProvider));
});
