//returns what api sends
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:unimate_app/core/api_constants.dart';
import 'package:unimate_app/core/network_exception.dart';
import 'package:unimate_app/models/dashboard.dart';

class DashboardService {

  //getSummary() api call
  Future<Dashboard> getSummary(String token) async {
    final response = await _handleRequest(() => http.get(
      Uri.parse("$baseUrl/dashboard"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization' : 'Bearer $token'
      },
    ),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Dashboard.fromJson(jsonDecode(response.body));
    } else {
      _throwError(jsonDecode(response.body));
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

  //throw error method
  Never _throwError(Map<String, dynamic> error){
    final message = error['message'];

    if (message is List) {
      throw Exception(message.join('\n'));
    } else {
      throw Exception(message ?? 'Something went wrong');
    }
  }
}