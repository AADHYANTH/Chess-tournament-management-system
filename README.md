# Chess Tournament Management System

Flutter app for managing chess tournaments with local SQLite storage and Riverpod state management.

## Folder Structure

```text
lib/
  db/
    database_helper.dart          # SQLite initialization and table creation
  models/
    player.dart
    tournament.dart
    chess_match.dart
  repositories/
    player_repository.dart
    tournament_repository.dart
    match_repository.dart
  providers/
    database_provider.dart
    player_provider.dart
    tournament_provider.dart
    match_provider.dart
    ranking_provider.dart
  screens/
    home_screen.dart
    players_screen.dart
    tournaments_screen.dart
    tournament_detail_screen.dart
  main.dart
```

## Database Schema

The app uses `sqflite` with four tables:

1. `players`
   - `id` INTEGER PRIMARY KEY AUTOINCREMENT
   - `name` TEXT NOT NULL
   - `rating` INTEGER NOT NULL

2. `tournaments`
   - `id` INTEGER PRIMARY KEY AUTOINCREMENT
   - `name` TEXT NOT NULL
   - `date` TEXT NOT NULL (ISO-8601 string)
   - `status` TEXT NOT NULL

3. `tournament_players` (join table)
   - `tournament_id` INTEGER NOT NULL
   - `player_id` INTEGER NOT NULL
   - PRIMARY KEY (`tournament_id`, `player_id`)

4. `matches`
   - `id` INTEGER PRIMARY KEY AUTOINCREMENT
   - `tournament_id` INTEGER NOT NULL
   - `player1_id` INTEGER NOT NULL
   - `player2_id` INTEGER NULL (NULL means bye)
   - `winner_id` INTEGER NULL
   - `round` INTEGER NOT NULL

## Run the App

From the project root:

```bash
flutter pub get
flutter run
```
