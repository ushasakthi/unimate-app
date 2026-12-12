import 'package:unimate_app/models/user.dart';

class AuthResponse {
  String? _accessToken;
  User? _user;

  AuthResponse({String? accessToken, User? user}) {
    if (accessToken != null) {
      _accessToken = accessToken;
    }
    if (user != null) {
      _user = user;
    }
  }

  String? get accessToken => _accessToken;
  set accessToken(String? accessToken) => _accessToken = accessToken;
  User? get user => _user;
  set user(User? user) => _user = user;

  AuthResponse.fromJson(Map<String, dynamic> json) {
    _accessToken = json['accessToken'];
    _user = json['user'] != null ? new User.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['accessToken'] = _accessToken;
    if (_user != null) {
      data['user'] = _user!.toJson();
    }
    return data;
  }
}
