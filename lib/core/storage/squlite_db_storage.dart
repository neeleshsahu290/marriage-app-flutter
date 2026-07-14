import 'dart:developer';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:swan_match/core/storage/app_prefs.dart';
import 'package:swan_match/core/storage/database_config.dart';
import 'package:swan_match/core/storage/pref_names.dart';
import 'package:swan_match/match_status.dart';
import 'package:swan_match/shared/models/user.dart';

class SQLiteDbStorage {
  static Database? db;
  static Future<Database>? _openFuture;

  static Future<Database> open() async {
    if (db != null) return db!;

    _openFuture ??= openDatabase(
      join(await getDatabasesPath(), DatabaseConfig.databaseName),
      onCreate: (db, version) {
        return _createDb(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute("DROP TABLE IF EXISTS recommended_matches");

          await db.execute(DatabaseConfig.createTableRecommendMatches);
        }
      },
      version: DatabaseConfig.databaseVersion,
    );

    db = await _openFuture;
    return db!;
  }

  static Future<void> _createDb(Database db) async {
    await Future.forEach(DatabaseConfig.createTableQueries, (
      createTableQuery,
    ) async {
      await db.execute(createTableQuery);
    });
  }

  static Future<void> clearFullDb() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, DatabaseConfig.databaseName);

      if (db != null) {
        await db!.close();
      }
      await deleteDatabase(path);

      db = null; // reset reference
      _openFuture = null; // reset future reference

      log("✅ Database cleared successfully");
    } catch (e) {
      log("❌ Error clearing DB: $e");
    }
  }

  Future<List<User>> getProfiles({
    required String status,
    bool? theyDeclined,
  }) async {
    try {
      if (db == null) {
        await open();
      }

      if (status == MatchStatus.ACCEPTED.name) {
        final List<Map<String, dynamic>> rows = await db!.rawQuery(
          DatabaseConfig.getProfilesByStatus,
          [status],
        );

        return rows.map((row) => User.fromDb(row)).toList();
      } else {
        bool isSentByMe = true;
        if (status == MatchStatus.RECIEVED.name) {
          status = MatchStatus.SENT.name;
          isSentByMe = false;
        }

        // Declined logic
        if (status == MatchStatus.REJECTED.name && theyDeclined != null) {
          isSentByMe = theyDeclined ? 1 == 1 : 0 == 1;
          isSentByMe = theyDeclined;
        }

        final List<Map<String, dynamic>> rows = await db!.rawQuery(
          DatabaseConfig.getProfilesByStatusByUser,
          [status, isSentByMe],
        );

        return rows.map((row) => User.fromDb(row)).toList();
      }
    } catch (e) {
      log("error $e");
    }
    return [];
  }

  Future<List<User>> getBlockedByMe(String userId) async {
    try {
      if (db == null) {
        await open();
      }

      final rows = await db!.rawQuery(DatabaseConfig.getBlockedByMe, [
        MatchStatus.BLOCKED.name,
        userId,
      ]);

      return rows.map((row) => User.fromDb(row)).toList();
    } catch (e) {
      log("getBlockedByMe error $e");
    }

    return [];
  }

  Future<void> changeMatchStatus({
    required String status,
    required String matchId,
  }) async {
    if (db == null) {
      await open();
    }
    final actionBy = AppPrefs.getString(PrefNames.userId);
    await db!.rawUpdate(DatabaseConfig.changeMatchStatus, [
      status,
      actionBy,
      matchId,
    ]);
  }

  Future<void> insertMatches(List<User> matches) async {
    try {
      if (db == null) await open();

      await db!.transaction((txn) async {
        final batch = txn.batch();

        for (final match in matches) {
          batch.insert(
            DatabaseConfig.recommendedMatchesTable,
            match.toDb(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        await batch.commit(noResult: true);
      });
    } catch (e) {
      log("error $e");
    }
  }

  Future<Map<String, dynamic>> isUserBlocked(
    String matchId,
    String currentUserId,
  ) async {
    if (db == null) await open();

    final result = await db!.rawQuery(
      '''
    SELECT status, action_by 
    FROM recommended_matches
    WHERE match_id = ?
    ''',
      [matchId],
    );

    if (result.isEmpty) {
      return {"isBlocked": false, "blockedBy": null};
    }

    final row = result.first;

    final status = row["status"];
    final actionBy = row["action_by"];

    return {"isBlocked": status == "BLOCKED", "blockedBy": actionBy};
  }
}
