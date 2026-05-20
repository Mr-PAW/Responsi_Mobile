import 'package:shared_preferences/shared_preferences.dart';

class AuthHelper {
  static const String _correctUsername = 'admin';
  static const String _correctPassword = 'admin123';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _loggedInUsernameKey = 'logged_in_username';

  Future<bool> loginUser(String username, String password) async {
    if (username == _correctUsername && password == _correctPassword) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isLoggedInKey, true);
      await prefs.setString(_loggedInUsernameKey, username);
      return true;
    }
    return false;
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  Future<String?> getLoggedInUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_loggedInUsernameKey);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_isLoggedInKey);
    await prefs.remove(_loggedInUsernameKey);
  }
}
