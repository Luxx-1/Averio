import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String keyUsername = "username";
  static const String keyPassword = "password";
  static const String keyLoggedIn = "logged_in";

  /// SIMPAN USERNAME + PASSWORD
  static Future<void> saveLogin(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyUsername, username);
    await prefs.setString(keyPassword, password);
    await prefs.setBool(keyLoggedIn, true);
  }

  /// CEK APAKAH SUDAH LOGIN
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyLoggedIn) ?? false;
  }

  /// AMBIL USERNAME
  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyUsername);
  }

  /// AMBIL PASSWORD
  static Future<String?> getPassword() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyPassword);
  }

  /// LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(keyUsername);
    await prefs.remove(keyPassword);
    await prefs.setBool(keyLoggedIn, false);
  }
}
