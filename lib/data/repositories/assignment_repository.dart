import 'package:unimate_app/models/assignment.dart';
import 'package:unimate_app/services/assignment_service.dart';
import 'package:unimate_app/services/token_storage.dart';

class AssignmentRepository {

  //call assignment service
  final AssignmentService _assignmentService = AssignmentService();
  final TokenStorage _tokenStorage = TokenStorage();

  Future<List<Assignment>> findAllAssignments(String search, String status, String priority) async {
    final token = await _getToken();

    return await _assignmentService.findAll(token, search, status, priority);
  }

  Future<Assignment> findAssignment(String id) async {
    final token = await _getToken();

    return await _assignmentService.findOne(token, id);
  }


  Future<Assignment> createAssignment(String title, String moduleName, String description,
      String startDate, String deadline, String? targetFinishDate, String priority) async {
    final token = await _getToken();

    return await _assignmentService.create(token, title, moduleName, description,startDate,deadline,targetFinishDate, priority);
  }

  Future<Assignment> updateAssignment(String id, String title, String moduleName, String description,
      String startDate, String deadline, String? targetFinishDate, String priority) async {
    final token = await _getToken();

    return await _assignmentService.update(token, id, title, moduleName, description,startDate,deadline,targetFinishDate, priority);
  }

  Future<Assignment> updateAssignmentStatus(String id, String status) async {
    final token = await _getToken();

    return await _assignmentService.updateStatus(token, id, status);
  }


  Future<void> deleteAssignment(String id) async {
    final token = await _getToken();

    return await _assignmentService.delete(token, id);
  }


  Future<String> _getToken() async {
    final token = await _tokenStorage.getToken();

    if (token == null) {
      throw Exception('Please log in again');
    }

    return token;
  }

}