import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chess_match.dart';
import '../models/player.dart';
import '../models/tournament.dart';
import '../providers/match_provider.dart';
import '../providers/player_provider.dart';
import '../providers/ranking_provider.dart';
import '../providers/tournament_provider.dart';

class TournamentDetailScreen extends ConsumerWidget {
  const TournamentDetailScreen({
    super.key,
    required this.tournament,
  });

  final Tournament tournament;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tournament.name),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Players'),
              Tab(text: 'Matches'),
              Tab(text: 'Rankings'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _PlayersTab(tournament: tournament),
            _MatchesTab(tournament: tournament),
            _RankingsTab(tournament: tournament),
          ],
        ),
      ),
    );
  }
}

class _PlayersTab extends ConsumerWidget {
  const _PlayersTab({required this.tournament});

  final Tournament tournament;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentId = tournament.id;
    if (tournamentId == null) {
      return const Center(child: Text('Tournament not found.'));
    }

    final playersAsync = ref.watch(tournamentPlayersProvider(tournamentId));

    return playersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error: $error')),
      data: (players) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                onPressed: () => _showAddPlayerDialog(context, ref, tournamentId),
                icon: const Icon(Icons.person_add),
                label: const Text('Add Player'),
              ),
            ),
            Expanded(
              child: players.isEmpty
                  ? const Center(
                      child: Text('No players in this tournament yet.'),
                    )
                  : ListView.separated(
                      itemCount: players.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final player = players[index];
                        return ListTile(
                          title: Text(player.name),
                          subtitle: Text('Rating: ${player.rating}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.person_remove),
                            tooltip: 'Remove player',
                            onPressed: () => _confirmRemovePlayer(
                              context,
                              ref,
                              tournamentId,
                              player,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showAddPlayerDialog(
    BuildContext context,
    WidgetRef ref,
    int tournamentId,
  ) async {
    final allPlayers = ref.read(playerProvider);
    final tournamentPlayers =
        await ref.read(tournamentPlayersProvider(tournamentId).future);
    final tournamentPlayerIds =
        tournamentPlayers.map((player) => player.id).toSet();
    final availablePlayers = allPlayers
        .where((player) => !tournamentPlayerIds.contains(player.id))
        .toList();

    if (!context.mounted) return;

    if (availablePlayers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All players are already in this tournament.'),
        ),
      );
      return;
    }

    final playerId = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Player to Tournament'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: availablePlayers.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final player = availablePlayers[index];
                return ListTile(
                  title: Text(player.name),
                  subtitle: Text('Rating: ${player.rating}'),
                  onTap: () => Navigator.pop(context, player.id),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );

    if (playerId == null || !context.mounted) return;

    await ref
        .read(tournamentProvider.notifier)
        .addPlayerToTournament(tournamentId, playerId);
    ref.invalidate(tournamentPlayersProvider(tournamentId));
  }

  Future<void> _confirmRemovePlayer(
    BuildContext context,
    WidgetRef ref,
    int tournamentId,
    Player player,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Remove Player'),
          content: Text('Remove ${player.name} from this tournament?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && player.id != null && context.mounted) {
      await ref.read(tournamentProvider.notifier).removePlayerFromTournament(
            tournamentId,
            player.id!,
          );
      ref.invalidate(tournamentPlayersProvider(tournamentId));
    }
  }
}

class _MatchesTab extends ConsumerWidget {
  const _MatchesTab({required this.tournament});

  final Tournament tournament;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentId = tournament.id;
    if (tournamentId == null) {
      return const Center(child: Text('Tournament not found.'));
    }

    final matchesAsync = ref.watch(matchesForTournamentProvider(tournamentId));
    final players = ref.watch(playerProvider);
    final playerNamesById = {
      for (final player in players)
        if (player.id != null) player.id!: player.name,
    };

    return Scaffold(
      body: matchesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (matches) {
          if (matches.isEmpty) {
            return const Center(
              child: Text('No matches yet. Generate the first round.'),
            );
          }

          final matchesByRound = <int, List<ChessMatch>>{};
          for (final match in matches) {
            matchesByRound.putIfAbsent(match.round, () => []).add(match);
          }
          final rounds = matchesByRound.keys.toList()..sort();

          return ListView.builder(
            itemCount: rounds.length,
            itemBuilder: (context, index) {
              final round = rounds[index];
              final roundMatches = matchesByRound[round]!;
              return ExpansionTile(
                title: Text('Round $round'),
                children: roundMatches.map((match) {
                  final player1Name = playerNamesById[match.player1Id] ??
                      'Player #${match.player1Id}';
                  final player2Name = match.player2Id == null
                      ? 'Bye'
                      : (playerNamesById[match.player2Id] ??
                          'Player #${match.player2Id}');
                  final winnerLabel = match.winnerId == null
                      ? 'Pending'
                      : (playerNamesById[match.winnerId] ??
                          'Player #${match.winnerId}');

                  return ListTile(
                    title: Text('$player1Name vs $player2Name'),
                    subtitle: Text('Winner: $winnerLabel'),
                  );
                }).toList(),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _generateRound(context, ref, tournamentId),
        icon: const Icon(Icons.casino),
        label: const Text('Generate Round'),
      ),
    );
  }

  Future<void> _generateRound(
    BuildContext context,
    WidgetRef ref,
    int tournamentId,
  ) async {
    final matches = await ref.read(matchesForTournamentProvider(tournamentId).future);
    var nextRound = 1;
    if (matches.isNotEmpty) {
      nextRound = matches
              .map((match) => match.round)
              .reduce((current, next) => current > next ? current : next) +
          1;
    }

    await ref
        .read(matchControllerProvider)
        .generateRound(tournamentId, nextRound);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Round $nextRound generated.')),
      );
    }
  }
}

class _RankingsTab extends ConsumerWidget {
  const _RankingsTab({required this.tournament});

  final Tournament tournament;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentId = tournament.id;
    if (tournamentId == null) {
      return const Center(child: Text('Tournament not found.'));
    }

    final standingsAsync = ref.watch(standingsProvider(tournamentId));

    return standingsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error: $error')),
      data: (standings) {
        if (standings.isEmpty) {
          return const Center(
            child: Text('No standings yet. Add players and generate rounds.'),
          );
        }

        return ListView.separated(
          itemCount: standings.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final standing = standings[index];
            final leading = _buildRankIcon(index);
            return ListTile(
              leading: leading,
              title: Text(standing.player.name),
              subtitle: Text(
                'Wins: ${standing.wins} · Matches: ${standing.matchesPlayed}',
              ),
              trailing: Text('#${index + 1}'),
            );
          },
        );
      },
    );
  }

  Widget _buildRankIcon(int index) {
    switch (index) {
      case 0:
        return const Icon(Icons.emoji_events, color: Colors.amber);
      case 1:
        return const Icon(Icons.emoji_events, color: Colors.grey);
      case 2:
        return const Icon(Icons.emoji_events, color: Colors.brown);
      default:
        return CircleAvatar(
          radius: 12,
          child: Text('${index + 1}'),
        );
    }
  }
}
