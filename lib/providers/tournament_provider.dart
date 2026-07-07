import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/player.dart';
import '../models/tournament.dart';
import '../repositories/tournament_repository.dart';
import 'database_provider.dart';

final tournamentRepositoryProvider = Provider<TournamentRepository>((ref) {
  return TournamentRepository(ref.watch(databaseHelperProvider));
});

class TournamentNotifier extends StateNotifier<List<Tournament>> {
  TournamentNotifier(this._repository) : super(const []) {
    loadTournaments();
  }

  final TournamentRepository _repository;

  Future<void> loadTournaments() async {
    state = await _repository.getAll();
  }

  Future<void> addTournament(Tournament tournament) async {
    await _repository.add(tournament);
    await loadTournaments();
  }

  Future<void> updateTournament(Tournament tournament) async {
    await _repository.update(tournament);
    await loadTournaments();
  }

  Future<void> deleteTournament(int id) async {
    await _repository.delete(id);
    await loadTournaments();
  }

  Future<void> addPlayerToTournament(int tournamentId, int playerId) async {
    await _repository.addPlayerToTournament(tournamentId, playerId);
  }

  Future<void> removePlayerFromTournament(int tournamentId, int playerId) async {
    await _repository.removePlayerFromTournament(tournamentId, playerId);
  }
}

final tournamentProvider =
    StateNotifierProvider<TournamentNotifier, List<Tournament>>((ref) {
  return TournamentNotifier(ref.watch(tournamentRepositoryProvider));
});

final tournamentPlayersProvider =
    FutureProvider.family<List<Player>, int>((ref, tournamentId) async {
  final repository = ref.watch(tournamentRepositoryProvider);
  return repository.getPlayersForTournament(tournamentId);
});
