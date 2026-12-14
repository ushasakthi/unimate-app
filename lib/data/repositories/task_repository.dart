import 'package:unimate_app/models/task.dart';
import 'package:unimate_app/services/task_service.dart';
import 'package:unimate_app/services/token_storage.dart';

class TaskRepository {
  //call task service
  final TaskService _taskService = TaskService();
  final TokenStorage _tokenStorage = TokenStorage();


  Future<List<Task>> findAllTasks(String assignmentId) async {
    final token = await _getToken();

    return await _taskService.findAll(token, assignmentId);
  }

  Future<Task> createTask(String assignmentId, String title, String? dueDate, int? sortOrder, bool? isDone) async {
    final token = await _getToken();

    return await _taskService.create(token, assignmentId, title, dueDate,sortOrder,isDone);
  }

  //passing optional parameters
  Future<Task> updateTask(String id, {String? title, String? dueDate, int? sortOrder,
      bool? isDone, bool clearDueDate = false}) async {
    final token = await _getToken();

    return await _taskService.update(token, id,
        title:title,dueDate:dueDate,sortOrder:sortOrder,isDone:isDone,clearDueDate:clearDueDate);
  }

  Future<void> deleteTask(String id) async {
    final token = await _getToken();

    return await _taskService.delete(token, id);
  }

  Future<String> _getToken() async {
    final token = await _tokenStorage.getToken();
    if (token == null) {
      throw Exception('Please log in again');
    }
    return token;
  }
}