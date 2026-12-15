import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:unimate_app/core/api_constants.dart';
import 'package:unimate_app/core/network_exception.dart';
import 'package:unimate_app/models/auth_response.dart';
import 'package:unimate_app/models/user.dart';

//returns what api sends
class AuthService {
  //login api call
  Future<AuthResponse> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/auth/login"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return AuthResponse.fromJson(jsonDecode(response.body));
      } else {
        _throwError(jsonDecode(response.body));
      }
    } on http.ClientException {
      //handle network connection failure
      throw NetworkException(
        'Unable to connect to server. Please check your internet connection.',
      );
    }
  }

  //register api call
  Future<AuthResponse> register(
    String name,
    String email,
    String password,
    String confirmPassword,
  ) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/auth/register"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'name': name,
          'email': email,
          'password': password,
          'confirmPassword': confirmPassword,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return AuthResponse.fromJson(jsonDecode(response.body));
      } else {
        _throwError(jsonDecode(response.body));
      }
    } on http.ClientException {
      //handle network connection failure
      throw NetworkException(
        'Unable to connect to server. Please check your internet connection.',
      );
    }
  }

  //getMe api call
  Future<User> getMe(String token) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/auth/me"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return User.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 401) {
        //invalid or expired token
        throw UnauthorizedException('Session expired');
      }else if (response.statusCode >= 500) {
        //temporary server failure
        throw NetworkException('Server temporarily unavailable');
      }  else {
        _throwError(jsonDecode(response.body));
      }
    } on http.ClientException {
      //network connection failure
      throw NetworkException('Unable to connect to server');
    } on FormatException {
      //server returned an invalid JSON response
      throw NetworkException('Invalid server response');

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
}
