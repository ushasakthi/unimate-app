import 'package:unimate_app/models/assignment.dart';

class AssignmentMapper {

  //convert assignment model into SQLite record
  static Map<String, dynamic> toLocal(
      Assignment assignment,
      String syncStatus,
      ) {
    return {
      'serverId': assignment.sId,
      'userId': assignment.userId,
      'title': assignment.title,
      'moduleName': assignment.moduleName,
      'description': assignment.description,
      'startDate': assignment.startDate,
      'deadline': assignment.deadline,
      'targetFinishDate': assignment.targetFinishDate,
      'status': assignment.status,
      'priority': assignment.priority,
      'createdAt': assignment.createdAt,
      'updatedAt': assignment.updatedAt,
      'totalTasks': assignment.totalTasks ?? 0,
      'doneTasks': assignment.doneTasks ?? 0,
      'syncStatus': syncStatus,
    };
  }

  // convert SQLite record into assignment model
  static Assignment fromLocal(Map<String, dynamic> data) {
    final assignment = Assignment.fromJson({
      '_id': data['serverId'],
      'userId': data['userId'],
      'title': data['title'],
      'moduleName': data['moduleName'],
      'description': data['description'],
      'startDate': data['startDate'],
      'deadline': data['deadline'],
      'targetFinishDate': data['targetFinishDate'],
      'status': data['status'],
      'priority': data['priority'],
      'createdAt': data['createdAt'],
      'updatedAt': data['updatedAt'],
      'totalTasks': data['totalTasks'],
      'doneTasks': data['doneTasks'],
    });

    //assign additional properties used for offline functionality
    assignment.localId = data['localId'] as int;
    assignment.syncStatus = data['syncStatus'] as String;

    return assignment;
  }
}