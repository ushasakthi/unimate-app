import 'package:unimate_app/core/network_exception.dart';
import 'package:unimate_app/services/token_storage.dart';
import 'package:unimate_app/models/user.dart';
import 'package:unimate_app/services/auth_service.dart';

//repository return the data fetch from API to relative provider
class AuthRepository {
  //call auth api call and token storage class
  final AuthService _authService = AuthService();
  final TokenStorage _tokenStorage = TokenStorage();

  Future<User> login(String email, String password) async {
    final result = await _authService.login(email, password);

    final accessToken = result.accessToken;
    final user = result.user;

    if (accessToken == null || user == null) {
      throw Exception('Invalid login response');
    }

    await _tokenStorage.saveToken(accessToken);
    await _tokenStorage.saveUserId(user.id!); //save user id
    await _tokenStorage.saveUser(user); //save user data
    return user;
  }

  Future<User> register(String name, String email, String password,
      String confirmPassword) async {
    final result = await _authService.register(name, email, password,confirmPassword);

    final accessToken = result.accessToken;
    final user = result.user;

    if (accessToken == null || user == null) {
      throw Exception('Invalid register response');
    }

    await _tokenStorage.saveToken(accessToken);
    await _tokenStorage.saveUserId(user.id!); //save user id
    await _tokenStorage.saveUser(user); //save user data
    return user;
  }

  //return the logged in user token to provider
  Future<User?> getCurrentUser() async {
    final token = await _tokenStorage.getToken();

    if (token == null) {
      return null;
    }

    try {
      final user = await _authService.getMe(token);

      await _tokenStorage.saveUserId(user.id!);
      await _tokenStorage.saveUser(user);

      return user;
    } on NetworkException {
      //return cached user when offline
      return await _tokenStorage.getCachedUser();
    } on UnauthorizedException {
      //clear session if token is invalid or expired
      await logout();
      return null;
    }
  }

  Future<void> logout() async {
    //remove locally stored session and user details
    await _tokenStorage.deleteToken();
    await _tokenStorage.deleteUserId();
    await _tokenStorage.deleteCachedUser();
  }


  Future<bool> isLoggedIn() async {
    final token = await _tokenStorage.getToken();

    if(token != null){
      return true;
    }

    return false;
  }
}