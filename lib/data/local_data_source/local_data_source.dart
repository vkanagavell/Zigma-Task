import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class PendingAction {
  final int id;
  final int userId;
  final String type;
  final Map<String, dynamic> payload;
  final int createdAt;

  const PendingAction({
    required this.id,
    required this.userId,
    required this.type,
    required this.payload,
    required this.createdAt,
  });
}

/// SQFlite database of the phone.
///
/// cache            : the last answer of every list API (works offline)
/// pending_actions  : things done offline, sent to the server later
///                    (leave requests, task status changes)
class LocalDataSource {
  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'zigma_app.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE cache (
            cache_key  TEXT PRIMARY KEY,
            json       TEXT NOT NULL,
            updated_at INTEGER NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE pending_actions (
            id         INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id    INTEGER NOT NULL,
            type       TEXT NOT NULL,
            payload    TEXT NOT NULL,
            created_at INTEGER NOT NULL
          )''');
      },
    );
  }

  // ---------------- cache
  Future<void> putJson(String key, Object? value) async {
    final db = await _database;
    await db.insert('cache', {
      'cache_key': key,
      'json': jsonEncode(value),
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<dynamic> getJson(String key) async {
    final db = await _database;
    final rows = await db.query(
      'cache',
      where: 'cache_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return jsonDecode(rows.first['json'] as String);
  }

  /// Called on logout, so the next person on this phone sees nothing.
  /// The offline queue is kept (it belongs to a user id).
  Future<void> clearCache() async {
    final db = await _database;
    await db.delete('cache');
  }

  // ---------------- offline queue
  Future<int> addPending(
    int userId,
    String type,
    Map<String, dynamic> payload,
  ) async {
    final db = await _database;
    return db.insert('pending_actions', {
      'user_id': userId,
      'type': type,
      'payload': jsonEncode(payload),
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<PendingAction>> pending(int userId, {String? type}) async {
    final db = await _database;
    final rows = await db.query(
      'pending_actions',
      where: type == null ? 'user_id = ?' : 'user_id = ? AND type = ?',
      whereArgs: type == null ? [userId] : [userId, type],
      orderBy: 'id ASC',
    );
    return rows
        .map(
          (r) => PendingAction(
            id: r['id'] as int,
            userId: r['user_id'] as int,
            type: r['type'] as String,
            payload: Map<String, dynamic>.from(
              jsonDecode(r['payload'] as String) as Map,
            ),
            createdAt: r['created_at'] as int,
          ),
        )
        .toList();
  }

  Future<void> removePending(int id) async {
    final db = await _database;
    await db.delete('pending_actions', where: 'id = ?', whereArgs: [id]);
  }
}
