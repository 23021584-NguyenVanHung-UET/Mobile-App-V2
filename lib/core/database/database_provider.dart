import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import 'database_helper.dart';

final databaseProvider = FutureProvider<Database>((ref) async {
  final db = await DatabaseHelper.database;
  ref.onDispose(() => DatabaseHelper.close());
  return db;
});
