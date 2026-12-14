import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:unimate_app/core/api_constants.dart';
import 'package:unimate_app/models/task.dart';

//returns what api sends
class TaskService {
  //findAll() api call
  Future<List<Task>> findAll(String token, String assignmentId) async {
    final response = await _handleRequest(
      () => http.get(
        Uri.parse("$baseUrl/assignments/$assignmentId/tasks"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      ),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = _decodeResponse(response.body);
      return data.map((item) => Task.fromJson(item)).toList();
    } else {
      _throwError(_decodeResponse(response.body));
    }
  }

  //create api call
  Future<Task> create(
    String token,
    String assignmentId,
    String title,
    String? dueDate,
    int? sortOrder,
    bool? isDone,
  ) async {
    final response = await _handleRequest(
      () => http.post(
        Uri.parse("$baseUrl/assignments/$assignmentId/tasks"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(<String, dynamic>{
          'title': title,
          'dueDate': dueDate,
          if (sortOrder != null) 'sortOrder': sortOrder,
          if (isDone != null) 'isDone': isDone,
        }),
      ),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Task.fromJson(_decodeResponse(response.body));
    } else {
      _throwError(_decodeResponse(response.body));
    }
  }

  //update api call
  Future<Task> update(
    String token,
    String id, {
    String? title,
    String? dueDate,
    int? sortOrder,
    bool? isDone,
    bool clearDueDate = false,
  }) async {
    final response = await _handleRequest(
      () => http.put(
        Uri.parse("$baseUrl/tasks/$id"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(<String, dynamic>{
          if (title != null) 'title': title,
          if (dueDate != null || clearDueDate) 'dueDate': dueDate,
          if (sortOrder != null) 'sortOrder': sortOrder,
          if (isDone != null) 'isDone': isDone,
        }),
      ),
    );

    if (response.statusCode == 200) {
      return Task.fromJson(_decodeResponse(response.body));
    } else {
      _throwError(_decodeResponse(response.body));
    }
  }

  //delete api call
  Future<void> delete(String token, String id) async {
    final response = await _handleRequest(
      () => http.delete(
        Uri.parse("$baseUrl/tasks/$id"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      ),
    );

    if (response.statusCode == 200) {
      return;
    } else {
      _throwError(_decodeResponse(response.body));
    }
  }

  //throw error method
  Never _throwError(Map<String, dynamic> error) {
    final message = error['message'];

    if (message is List) {
      throw Exception(message.join('\n'));
    } else {
      throw Exception(message ?? 'Something went wrong');
    }
  }

  //handle network errors
  Future<http.Response> _handleRequest(
    Future<http.Response> Function() request,
  ) async {
    try {
      return await request();
    } on http.ClientException {
      throw Exception(
        'Unable to connect. Please check your internet connection.',
      );
    }
  }

  //handle invalid json
  dynamic _decodeResponse(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      throw Exception('Something went wrong. Please try again.');
    }
  }
}
