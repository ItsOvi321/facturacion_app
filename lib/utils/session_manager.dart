import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String _tokenKey = 'auth_token';
  static const String _matriculaKey = 'matricula_capitan';

  // Guardar token después del login
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // Leer token (para saber si hay sesión activa)
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Guardar matrícula (la del capitán, para el header antes del login)
  static Future<void> saveMatricula(String matricula) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_matriculaKey, matricula);
  }

  // Leer matrícula
  static Future<String?> getMatricula() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_matriculaKey);
  }

  // Borrar sesión (logout)
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    // Nota: la matrícula no se borra, porque siempre la necesitamos para el header
  }
}
