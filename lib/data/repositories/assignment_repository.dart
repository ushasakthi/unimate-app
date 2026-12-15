import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:unimate_app/core/network_exception.dart';
import 'package:unimate_app/core/sync_status.dart';
import 'package:unimate_app/data/local/assignment_local_data_source.dart';
import 'package:unimate_app/data/local/assignment_mapper.dart';
import 'package:unimate_app/models/assignment.dart';
import 'package:unimate_app/services/assignment_service.dart';
import 'package:unimate_app/services/token_storage.dart';

class AssignmentRepository {
  //call assignment service
  final AssignmentService _assignmentService = AssignmentService();
  final TokenStorage _tokenStorage = TokenStorage();

  //access local SQLite database queries
  final AssignmentLocalDataSource _localDataSource = AssignmentLocalDataSource();
  final Connectivity _connectivity = Connectivity(); //check device connection

//retrieve assignments from server or local database
  Future<List<Assignment>> findAllAssignments(String search, String status, String priority,) async {
    final userId = await _getUserId();

    if (!await _isOffline()) { //when have connection
      try {
        final token = await _getToken();

        //retrieve all assignments for local storage
        final assignments = await _assignmentService.findAll(token, '', '', '',);

        //convert server obj to local obj
        final records = assignments.map((assignment) {
          assignment.userId = userId;

          return AssignmentMapper.toLocal(
            assignment, SyncStatus.synced,
          );
        }).toList();

        //refresh local records with new db records
        await _localDataSource.refreshAssignments(userId, records);
      } on NetworkException {
        //display cached assignments if no connection
      }
    }

    //get both cached and pending assignments from SQLite
    final rows = await _localDataSource.getAssignments(userId);
    final assignments = rows.map(AssignmentMapper.fromLocal).toList();

    //apply search and filters locally
    return assignments.where((assignment) {
      final query = search.toLowerCase();

      final matchesSearch =
          (assignment.title ?? '').toLowerCase().contains(query) ||
              (assignment.moduleName ?? '').toLowerCase().contains(query);

      final matchesStatus =
          status.isEmpty || assignment.status == status;

      final matchesPriority =
          priority.isEmpty || assignment.priority == priority;

      return matchesSearch && matchesStatus && matchesPriority;
    }).toList();
  }

  //find assignment from server or local database
  Future<Assignment> findAssignment(String id) async {
    final userId = await _getUserId();

    //find assignment created offline
    if (id.startsWith('local_')) {
      //local_1
      final localId = int.parse(id.substring(6)); // remove local_ prefix and convert remaining ID to integer

      // retrieve assignment using SQLite local ID
      final row = await _localDataSource.getAssignmentById(
        localId, userId,
      );

      if (row == null) {
        throw Exception('Assignment not found');
      }

      return AssignmentMapper.fromLocal(row);
    }

    //get assignment from server
    if (!await _isOffline()) {
      try {
        final token = await _getToken();
        return await _assignmentService.findOne(token, id);
      } on NetworkException {
        //continue to local database
      }
    }

    //get cached assignment when offline
    final row = await _localDataSource.getAssignmentByServerId(
      id, userId,
    );

    if (row == null) {
      throw Exception('Assignment not available offline');
    }

    return AssignmentMapper.fromLocal(row);
  }

  //create assignment online or save locally when offline
  Future<Assignment> createAssignment(
      String title,
      String moduleName,
      String description,
      String startDate,
      String deadline,
      String? targetFinishDate,
      String priority,
      ) async {
    final token = await _getToken();
    final userId = await _getUserId();

    //create assignment through API when online
    if (!await _isOffline() && await _assignmentService.isServerReachable(token)) {
      return await _assignmentService.create(
        token, title, moduleName, description,
        startDate, deadline, targetFinishDate, priority,
      );
    }

    //create local assignment when offline
    final now = DateTime.now().toUtc().toIso8601String();

    //prepare assignment data for SQLite columns
    final data = <String, dynamic>{
      'userId': userId,
      'title': title,
      'moduleName': moduleName,
      'description': description,
      'startDate': startDate,
      'deadline': deadline,
      'targetFinishDate': targetFinishDate,
      'priority': priority,
      'status': 'not_started',
      'totalTasks': 0,
      'doneTasks': 0,
      'createdAt': now,
      'updatedAt': now,
      'syncStatus': SyncStatus.pendingCreate, //pending creation
    };

    //save assignment in SQLite
    final localId = await _localDataSource.insertAssignment(data);

    data['localId'] = localId; //save generated local_id

    return AssignmentMapper.fromLocal(data);
  }

  Future<Assignment> updateAssignment(
    String id,
    String title,
    String moduleName,
    String description,
    String startDate,
    String deadline,
    String? targetFinishDate,
    String priority,
  ) async {
    await _requireOnline(id);
    final token = await _getToken();

    return await _assignmentService.update(
      token,
      id,
      title,
      moduleName,
      description,
      startDate,
      deadline,
      targetFinishDate,
      priority,
    );
  }

  Future<Assignment> updateAssignmentStatus(String id, String status) async {
    await _requireOnline(id);
    final token = await _getToken();

    return await _assignmentService.updateStatus(token, id, status);
  }


  //delete assignment from server and local database
  Future<void> deleteAssignment(String id) async {
    await _requireOnline(id);
    final token = await _getToken();
    final userId = await _getUserId();

    await _assignmentService.delete(token, id);
    await _localDataSource.deleteAssignment(id, userId); //remove cached record also
  }

  Future<String> _getToken() async {
    final token = await _tokenStorage.getToken();

    if (token == null) {
      throw Exception('Please log in again');
    }

    return token;
  }

  //check network connectivity
  Future<bool> _isOffline() async {
    final result = await _connectivity.checkConnectivity();
    return result.contains(ConnectivityResult.none); // return true if no network connection is available
  }

  //get stored user ID
  Future<String> _getUserId() async {
    final userId = await _tokenStorage.getUserId();

    if (userId == null) {
      throw Exception('Please log in again');
    }

    return userId;
  }

  //check whether assignment can be modified
  Future<void> _requireOnline(String id) async {
    if (id.startsWith('local_')) {// cannot modify if  not save in server
      throw Exception('Sync this assignment first');
    }

    if (await _isOffline()) {
      throw NetworkException('You are offline');
    }
  }
}
