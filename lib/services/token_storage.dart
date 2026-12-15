import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:unimate_app/models/user.dart';

//save token in mobile localStorage same as localStorage.setItem
class TokenStorage {
  //creates the storage object
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  static const String _tokenKey = 'jwt';

  // Store JWT
  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token);
  }

// Retrieve JWT
  Future<String?> getToken() async {
    return await _secureStorage.read(key: _tokenKey );
  }

// Delete JWT
  Future<void> deleteToken() async {
    await _secureStorage.delete(key: _tokenKey );
  }

  // save loggedin user_id
  Future<void> saveUserId(String userId) async {
    await _secureStorage.write(key: 'userId', value: userId);
  }

// get loggedin userid
  Future<String?> getUserId() async {
    return await _secureStorage.read(key: 'userId');
  }

// remove user when logging out
  Future<void> deleteUserId() async {
    await _secureStorage.delete(key: 'userId');
  }

  // save user details for offline access
  Future<void> saveUser(User user) async {
    await _secureStorage.write(
      key: 'cachedUser',
      value: jsonEncode(user.toJson()),
    );
  }

// get cached user details
  Future<User?> getCachedUser() async {
    final data = await _secureStorage.read(key: 'cachedUser');

    if (data == null) return null;

    return User.fromJson(jsonDecode(data));
  }

// remove cached user details
  Future<void> deleteCachedUser() async {
    await _secureStorage.delete(key: 'cachedUser');
  }
}