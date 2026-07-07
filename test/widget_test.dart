import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:chess_tournament_management_system/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  testWidgets('Home screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: ChessTournamentApp(),
      ),
    );

    expect(find.text('Chess Tournament Management System'), findsOneWidget);
  });
}
