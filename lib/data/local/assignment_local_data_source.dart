import 'package:unimate_app/data/local/database_helper.dart';
import 'package:unimate_app/core/sync_status.dart';

class AssignmentLocalDataSource {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  // save an assignment in SQLite
  Future<int> insertAssignment(Map<String, dynamic> data) async {
    final db = await _databaseHelper.database;
    return await db.insert('assignments', data);
  }

  // get all user assignments
  Future<List<Map<String, dynamic>>> getAssignments(String userId) async {
    final db = await _databaseHelper.database;

    return await db.query(
      'assignments',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'deadline ASC',
    );
  }

  // find assignment using local id
  Future<Map<String, dynamic>?> getAssignmentById(int localId, String userId,) async {
    final db = await _databaseHelper.database;

    final rows = await db.query(
      'assignments',
      where: 'localId = ? AND userId = ?',
      whereArgs: [localId, userId],
    );

    return rows.isEmpty ? null : rows.first;
  }

  // find assignment using server id
  Future<Map<String, dynamic>?> getAssignmentByServerId(String serverId, String userId,) async {
    final db = await _databaseHelper.database;

    final rows = await db.query(
      'assignments',
      where: 'serverId = ? AND userId = ?',
      whereArgs: [serverId, userId],
    );

    return rows.isEmpty ? null : rows.first;
  }

  // update the local record after sync
  Future<void> updateAssignment(int localId, String userId, Map<String, dynamic> data,) async {
    final db = await _databaseHelper.database;

    await db.update(
      'assignments',
      data,
      where: 'localId = ? AND userId = ?',
      whereArgs: [localId, userId],
    );
  }

  // get assignment need to sync
  Future<List<Map<String, dynamic>>> getPendingAssignments(String userId,) async {
    final db = await _databaseHelper.database;

    return await db.query(
      'assignments',
      where: 'userId = ? AND syncStatus = ?',
      whereArgs: [userId, SyncStatus.pendingCreate],
      orderBy: 'createdAt ASC',
    );
  }

  // count assignments need to sync
  Future<int> getPendingCount(String userId) async {
    final rows = await getPendingAssignments(userId);
    return rows.length;
  }

  //refresh cached assignments without removing pending assignments
  Future<void> refreshAssignments(String userId, List<Map<String, dynamic>> assignments,) async {
    final db = await _databaseHelper.database;

    //perform delete old synced records and insert
    await db.transaction((txn) async {
      await txn.delete(
        'assignments',
        where: 'userId = ? AND syncStatus = ?',
        whereArgs: [userId, SyncStatus.synced],
      );

      for (final assignment in assignments) {
        await txn.insert('assignments', assignment);
      }
    });
  }

  //remove deleted assignment from local database
  Future<void> deleteAssignment(String serverId, String userId) async {
    final db = await _databaseHelper.database;

    await db.delete(
      'assignments',
      where: 'serverId = ? AND userId = ?',
      whereArgs: [serverId, userId],
    );
  }
}
