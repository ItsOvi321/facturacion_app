import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String _tokenKey = 'auth_token';
  static const String _matriculaKey = 'matricula_capitan';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> saveMatricula(String matricula) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_matriculaKey, matricula);
  }

  static Future<String?> getMatricula() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_matriculaKey);
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }
}
