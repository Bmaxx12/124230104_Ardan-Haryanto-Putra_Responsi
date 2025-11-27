import '../services/sharedPreferences.dart';

class AuthController {
  final SharedPreferencesService _prefsService = SharedPreferencesService();

  Future<bool> register(String username, String password) async {
    if (username.isEmpty || password.isEmpty) {
      return false;
    }
    return await _prefsService.registerUser(username, password);
  }

  Future<bool> login(String username, String password) async {
    if (username.isEmpty || password.isEmpty) {
      return false;
    }
    return await _prefsService.loginUser(username, password);
  }

  Future<String?> getLoggedInUsername() async {
    return await _prefsService.getLoggedInUser();
  }

  Future<bool> logout() async {
    return await _prefsService.logoutUser();
  }

  Future<bool> isLoggedIn() async {
    return await _prefsService.isLoggedIn();
  }
}