import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/database_helper.dart';

final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

final databaseProvider = FutureProvider((ref) async {
  final helper = ref.watch(databaseHelperProvider);
  return helper.database;
});
