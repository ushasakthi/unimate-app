import 'package:unimate_app/data/local/assignment_local_data_source.dart';
import 'package:unimate_app/services/assignment_service.dart';
import 'package:unimate_app/services/token_storage.dart';
import 'package:unimate_app/data/local/assignment_mapper.dart';
import 'package:unimate_app/core/sync_status.dart';

class SyncService {
  final AssignmentService _assignmentService = AssignmentService();
  final TokenStorage _tokenStorage = TokenStorage();
  final AssignmentLocalDataSource _localDataSource = AssignmentLocalDataSource();

  //track whether sync is already running
  static bool _isSyncing = false;

  // sync assignments created offline
  Future<void> syncAssignments() async {
    if (_isSyncing) return; //cant do multiple sync operations

    _isSyncing = true; //sync started

    try {
      final token = await _tokenStorage.getToken();
      final userId = await _tokenStorage.getUserId();

      if (token == null || userId == null) return;

      //get pending not sync objects
      final pending = await _localDataSource.getPendingAssignments(userId);

      for (final row in pending) {
        final assignment = AssignmentMapper.fromLocal(row); //convert into assignmnet server object

        if (assignment.syncStatus != SyncStatus.pendingCreate) {
          continue;
        }

        //create assignment in mongoDB
        final result = await _assignmentService.create(
          token,
          assignment.title!,
          assignment.moduleName ?? '',
          assignment.description ?? '',
          assignment.startDate!,
          assignment.deadline!,
          assignment.targetFinishDate,
          assignment.priority!,
        );

        result.userId = userId;

        //update existing sqllite record with synced status
        await _localDataSource.updateAssignment(
          assignment.localId!,
          userId,
          AssignmentMapper.toLocal(result, SyncStatus.synced),
        );
      }
    } finally {
      _isSyncing = false;
    }
  }

  // return the number of pending unsync assignments
  Future<int> getPendingCount() async {
    final userId = await _tokenStorage.getUserId();

    if (userId == null) return 0;

    return await _localDataSource.getPendingCount(userId);
  }
}