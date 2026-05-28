import 'package:sqflite/sqflite.dart';

import 'database_helper.dart';

abstract class BaseDao<T> {
  String get tableName;

  Map<String, dynamic> toMap(T item);
  T fromMap(Map<String, dynamic> map);

  Future<Database> get _db => DatabaseHelper.database;

  Future<int> insert(T item) async {
    final db = await _db;
    return db.insert(tableName, toMap(item),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<T>> getAll({
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    final db = await _db;
    final maps = await db.query(
      tableName,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    );
    return maps.map(fromMap).toList();
  }

  Future<T?> getById(int id) async {
    final db = await _db;
    final maps = await db.query(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return fromMap(maps.first);
  }

  Future<int> update(int id, Map<String, dynamic> values) async {
    final db = await _db;
    return db.update(tableName, values, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> count({String? where, List<Object?>? whereArgs}) async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM $tableName'
          '${where != null ? ' WHERE $where' : ''}',
      whereArgs,
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
