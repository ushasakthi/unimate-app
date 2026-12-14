import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:unimate_app/core/api_constants.dart';
import 'package:unimate_app/models/reference.dart';

//returns what api sends
class ReferenceService {
  //findAll() api call
  Future<List<Reference>> findAll(String token, String assignmentId) async {
    final response = await _handleRequest(
          () => http.get(
        Uri.parse("$baseUrl/assignments/$assignmentId/references"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      ),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = _decodeResponse(response.body);
      return data.map((item) => Reference.fromJson(item)).toList();
    } else {
      _throwError(_decodeResponse(response.body));
    }
  }

  //create api call
  Future<Reference> create(
      String token,
      String assignmentId,
      String title,
      String url,
      String? note,
      ) async {
    final response = await _handleRequest(
          () => http.post(
        Uri.parse("$baseUrl/assignments/$assignmentId/references"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(<String, dynamic>{
          'title': title,
          'url': url,
          if (note != null) 'note': note,
        }),
      ),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Reference.fromJson(_decodeResponse(response.body));
    } else {
      _throwError(_decodeResponse(response.body));
    }
  }

  //update api call
  Future<Reference> update(
      String token,
      String id, {
        String? title,
        String? url,
        String? note,
      }) async {
    final response = await _handleRequest(
          () => http.put(
        Uri.parse("$baseUrl/references/$id"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(<String, dynamic>{
          if (title != null) 'title': title,
          if (url != null) 'url': url,
          if (note != null) 'note': note,
        }),
      ),
    );

    if (response.statusCode == 200) {
      return Reference.fromJson(_decodeResponse(response.body));
    } else {
      _throwError(_decodeResponse(response.body));
    }
  }

  //delete api call
  Future<void> delete(String token, String id) async {
    final response = await _handleRequest(
          () => http.delete(
        Uri.parse("$baseUrl/references/$id"),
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
