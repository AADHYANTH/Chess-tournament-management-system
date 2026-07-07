import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chess_match.dart';
import '../models/player.dart';
import '../repositories/match_repository.dart';
import '../repositories/tournament_repository.dart';
import 'database_provider.dart';
import 'ranking_provider.dart';
import 'tournament_provider.dart';

final matchRepositoryProvider = Provider<MatchRepository>((ref) {
  return MatchRepository(ref.watch(databaseHelperProvider));
});

class MatchController {
  MatchController(this._ref, this._matchRepository, this._tournamentRepository);

  final Ref _ref;
  final MatchRepository _matchRepository;
  final TournamentRepository _tournamentRepository;

  Future<void> generateRound(int tournamentId, int round) async {
    final players = await _tournamentRepository.getPlayersForTournament(
      tournamentId,
    );
    if (players.isEmpty) return;

    final shuffledPlayers = List<Player>.from(players)..shuffle();

    for (var i = 0; i < shuffledPlayers.length; i += 2) {
      final player1 = shuffledPlayers[i];
      final hasPair = i + 1 < shuffledPlayers.length;
      final player2 = hasPair ? shuffledPlayers[i + 1] : null;

      final winnerId = hasPair
          ? (Random().nextBool() ? player1.id : player2!.id)
          : player1.id;

      await _matchRepository.insertMatch(
        ChessMatch(
          tournamentId: tournamentId,
          player1Id: player1.id!,
          player2Id: player2?.id,
          winnerId: winnerId,
          round: round,
        ),
      );
    }

    _ref.invalidate(matchesForTournamentProvider(tournamentId));
    _ref.invalidate(standingsProvider(tournamentId));
  }
}

final matchControllerProvider = Provider<MatchController>((ref) {
  return MatchController(
    ref,
    ref.watch(matchRepositoryProvider),
    ref.watch(tournamentRepositoryProvider),
  );
});

final matchesForTournamentProvider =
    FutureProvider.family<List<ChessMatch>, int>((ref, tournamentId) async {
  final repository = ref.watch(matchRepositoryProvider);
  return repository.getMatchesForTournament(tournamentId);
});
