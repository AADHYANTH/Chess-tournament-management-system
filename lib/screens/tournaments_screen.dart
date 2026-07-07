import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/tournament.dart';
import '../providers/tournament_provider.dart';
import 'tournament_detail_screen.dart';

class TournamentsScreen extends ConsumerWidget {
  const TournamentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournaments = ref.watch(tournamentProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tournaments'),
      ),
      body: tournaments.isEmpty
          ? const Center(
              child: Text('No tournaments yet. Tap + to add one.'),
            )
          : ListView.separated(
              itemCount: tournaments.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final tournament = tournaments[index];
                return ListTile(
                  title: Text(tournament.name),
                  subtitle: Text(
                    '${_formatDate(tournament.date)} · ${tournament.status}',
                  ),
                  onTap: () {
                    if (tournament.id == null) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => TournamentDetailScreen(
                          tournament: tournament,
                        ),
                      ),
                    );
                  },
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () =>
                            _openTournamentDialog(context, ref, tournament),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () =>
                            _deleteTournament(context, ref, tournament),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openTournamentDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<void> _openTournamentDialog(
    BuildContext context,
    WidgetRef ref, [
    Tournament? tournament,
  ]) async {
    final result = await showDialog<Tournament>(
      context: context,
      builder: (_) => _TournamentDialog(tournament: tournament),
    );

    if (result == null || !context.mounted) return;

    final notifier = ref.read(tournamentProvider.notifier);
    if (tournament == null) {
      await notifier.addTournament(result);
    } else {
      await notifier.updateTournament(result);
    }
  }

  Future<void> _deleteTournament(
    BuildContext context,
    WidgetRef ref,
    Tournament tournament,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Tournament'),
        content: Text('Delete ${tournament.name}?'),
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

    if (confirmed == true && tournament.id != null && context.mounted) {
      await ref
          .read(tournamentProvider.notifier)
          .deleteTournament(tournament.id!);
    }
  }
}

class _TournamentDialog extends StatefulWidget {
  const _TournamentDialog({this.tournament});

  final Tournament? tournament;

  @override
  State<_TournamentDialog> createState() => _TournamentDialogState();
}

class _TournamentDialogState extends State<_TournamentDialog> {
  static const _statusOptions = ['upcoming', 'active', 'completed'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late DateTime _selectedDate;
  late String _selectedStatus;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.tournament?.name ?? '');
    _selectedDate = widget.tournament?.date ?? DateTime.now();
    _selectedStatus = widget.tournament?.status ?? _statusOptions.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.tournament != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Tournament' : 'Add Tournament'),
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
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date'),
              subtitle: Text(_formatDate(_selectedDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  setState(() => _selectedDate = picked);
                }
              },
            ),
            const SizedBox(height: 8),
            InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedStatus,
                  isExpanded: true,
                  items: _statusOptions
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedStatus = value);
                    }
                  },
                ),
              ),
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

            final tournament = Tournament(
              id: widget.tournament?.id,
              name: _nameController.text.trim(),
              date: _selectedDate,
              status: _selectedStatus,
            );
            Navigator.pop(context, tournament);
          },
          child: Text(isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
