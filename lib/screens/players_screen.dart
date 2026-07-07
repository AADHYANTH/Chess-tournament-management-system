import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/player.dart';
import '../providers/player_provider.dart';

class PlayersScreen extends ConsumerWidget {
  const PlayersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(playerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Players'),
      ),
      body: players.isEmpty
          ? const Center(child: Text('No players yet. Tap + to add one.'))
          : ListView.separated(
              itemCount: players.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final player = players[index];
                return ListTile(
                  title: Text(player.name),
                  subtitle: Text('Rating: ${player.rating}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _openPlayerDialog(context, ref, player),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _deletePlayer(context, ref, player),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openPlayerDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _openPlayerDialog(
    BuildContext context,
    WidgetRef ref, [
    Player? player,
  ]) async {
    final result = await showDialog<Player>(
      context: context,
      builder: (_) => _PlayerDialog(player: player),
    );

    if (result == null || !context.mounted) return;

    final notifier = ref.read(playerProvider.notifier);
    if (player == null) {
      await notifier.addPlayer(result);
    } else {
      await notifier.updatePlayer(result);
    }
  }

  Future<void> _deletePlayer(
    BuildContext context,
    WidgetRef ref,
    Player player,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Player'),
        content: Text('Delete ${player.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && player.id != null && context.mounted) {
      await ref.read(playerProvider.notifier).deletePlayer(player.id!);
    }
  }
}

class _PlayerDialog extends StatefulWidget {
  const _PlayerDialog({this.player});

  final Player? player;

  @override
  State<_PlayerDialog> createState() => _PlayerDialogState();
}

class _PlayerDialogState extends State<_PlayerDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _ratingController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.player?.name ?? '');
    _ratingController = TextEditingController(
      text: widget.player?.rating.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ratingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.player != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Player' : 'Add Player'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _ratingController,
              decoration: const InputDecoration(
                labelText: 'Rating',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a rating';
                }
                final rating = int.tryParse(value.trim());
                if (rating == null || rating < 0) {
                  return 'Enter a valid rating';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;

            final player = Player(
              id: widget.player?.id,
              name: _nameController.text.trim(),
              rating: int.parse(_ratingController.text.trim()),
            );
            Navigator.pop(context, player);
          },
          child: Text(isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
