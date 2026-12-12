import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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
}