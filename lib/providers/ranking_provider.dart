import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/player.dart';
import 'match_provider.dart';
import 'tournament_provider.dart';

class PlayerStanding {
  const PlayerStanding({
    required this.player,
    required this.wins,
    required this.matchesPlayed,
  });

  final Player player;
  final int wins;
  final int matchesPlayed;
}

final standingsProvider =
    FutureProvider.family<List<PlayerStanding>, int>((ref, tournamentId) async {
  final players = await ref.watch(tournamentPlayersProvider(tournamentId).future);
  final matches = await ref.watch(matchesForTournamentProvider(tournamentId).future);

  final winsByPlayer = <int, int>{};
  final matchesPlayedByPlayer = <int, int>{};

  for (final player in players) {
    if (player.id == null) continue;
    winsByPlayer[player.id!] = 0;
    matchesPlayedByPlayer[player.id!] = 0;
  }

  for (final match in matches) {
    matchesPlayedByPlayer[match.player1Id] =
        (matchesPlayedByPlayer[match.player1Id] ?? 0) + 1;

    if (match.player2Id != null) {
      matchesPlayedByPlayer[match.player2Id!] =
          (matchesPlayedByPlayer[match.player2Id!] ?? 0) + 1;
    }

    if (match.winnerId != null) {
      winsByPlayer[match.winnerId!] = (winsByPlayer[match.winnerId!] ?? 0) + 1;
    }
  }

  final standings = players
      .where((player) => player.id != null)
      .map(
        (player) => PlayerStanding(
          player: player,
          wins: winsByPlayer[player.id!] ?? 0,
          matchesPlayed: matchesPlayedByPlayer[player.id!] ?? 0,
        ),
      )
      .toList();

  standings.sort((a, b) {
    final winsCompare = b.wins.compareTo(a.wins);
    if (winsCompare != 0) return winsCompare;
    final playedCompare = a.matchesPlayed.compareTo(b.matchesPlayed);
    if (playedCompare != 0) return playedCompare;
    return a.player.name.compareTo(b.player.name);
  });

  return standings;
});
