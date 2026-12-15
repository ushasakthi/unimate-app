import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:unimate_app/core/api_constants.dart';
import 'package:unimate_app/core/network_exception.dart';
import 'package:unimate_app/models/assignment.dart';

//returns what api sends
class AssignmentService {
  //findAll() api call
  Future<List<Assignment>> findAll(
    String token,
    String search,
    String status,
    String priority,
  ) async {
    final response = await _handleRequest(
      () => http.get(
        Uri.parse("$baseUrl/assignments").replace(
          queryParameters: {
            if (search.isNotEmpty) 'search': search,
            if (status.isNotEmpty) 'status': status,
            if (priority.isNotEmpty) 'priority': priority,
          },
        ),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      ),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = _decodeResponse(response.body);
      return data.map((item) => Assignment.fromJson(item)).toList();
    } else {
      _throwError(_decodeResponse(response.body));
    }
  }

  //findOne() api call
  Future<Assignment> findOne(String token, String id) async {
    final response = await _handleRequest(
      () => http.get(
        Uri.parse("$baseUrl/assignments/$id"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      ),
    );

    if (response.statusCode == 200) {
      return Assignment.fromJson(_decodeResponse(response.body));
    } else {
      _throwError(_decodeResponse(response.body));
    }
  }

  //create api call
  Future<Assignment> create(
    String token,
    String title,
    String moduleName,
    String description,
    String startDate,
    String deadline,
    String? targetFinishDate,
    String priority,
  ) async {
    final response = await _handleRequest(
      () => http.post(
        Uri.parse("$baseUrl/assignments"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(<String, dynamic>{
          'title': title,
          'moduleName': moduleName,
          'description': description,
          'startDate': startDate,
          'deadline': deadline,
          'targetFinishDate': targetFinishDate,
          'priority': priority,
        }),
      ),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Assignment.fromJson(_decodeResponse(response.body));
    } else {
      _throwError(_decodeResponse(response.body));
    }
  }

  //update api call
  Future<Assignment> update(
    String token,
    String id,
    String title,
    String moduleName,
    String description,
    String startDate,
    String deadline,
    String? targetFinishDate,
    String priority,
  ) async {
    final response = await _handleRequest(
      () => http.put(
        Uri.parse("$baseUrl/assignments/$id"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(<String, dynamic>{
          'title': title,
          'moduleName': moduleName,
          'description': description,
          'startDate': startDate,
          'deadline': deadline,
          'targetFinishDate': targetFinishDate,
          'priority': priority,
        }),
      ),
    );

    if (response.statusCode == 200) {
      return Assignment.fromJson(_decodeResponse(response.body));
    } else {
      _throwError(_decodeResponse(response.body));
    }
  }

  //update status api call
  Future<Assignment> updateStatus(
    String token,
    String id,
    String status,
  ) async {
    final response = await _handleRequest(
      () => http.patch(
        Uri.parse("$baseUrl/assignments/$id/status"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(<String, dynamic>{'status': status}),
      ),
    );

    if (response.statusCode == 200) {
      return Assignment.fromJson(_decodeResponse(response.body));
    } else {
      _throwError(_decodeResponse(response.body));
    }
  }

  //delete api call
  Future<void> delete(String token, String id) async {
    final response = await _handleRequest(
      () => http.delete(
        Uri.parse("$baseUrl/assignments/$id"),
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
      //execute HTTP request and return response
      return await request();
    } on http.ClientException {
      throw NetworkException(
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

  //check whether backend server is reachable
  Future<bool> isServerReachable(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse("$baseUrl/auth/me"),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 90));
      return response.statusCode < 500;
    } on http.ClientException {
      return false;
    } on TimeoutException {
      return false;
    }
  }
}
