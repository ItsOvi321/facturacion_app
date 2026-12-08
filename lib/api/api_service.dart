import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/session_manager.dart';

class ApiService {
  // Matrícula del capitán del equipo
  static const String matriculaCapitan = '2022-0122';
  static const String baseUrl = 'https://factura.ia3x.com/apix';

  // Login: devuelve el token si es exitoso, o null si falla
  static Future<String?> login(String correo, String clave) async {
    await SessionManager.saveMatricula(matriculaCapitan);

    final url = Uri.parse('$baseUrl/auth/login');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': matriculaCapitan,
      },
      body: jsonEncode({'correo': correo, 'clave': clave}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['ok'] == true && data['token'] != null) {
        final token = data['token'] as String;
        await SessionManager.saveToken(token);
        return token;
      }
    }
    return null;
  }

  // Registro de usuario
  static Future<Map<String, dynamic>> registro(
    String correo,
    String clave,
    String nombre,
  ) async {
    final url = Uri.parse('$baseUrl/usuarios');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': matriculaCapitan,
      },
      body: jsonEncode({'correo': correo, 'clave': clave, 'nombre': nombre}),
    );
    return jsonDecode(response.body);
  }

  // Recuperar clave (solicita clave temporal)
  static Future<Map<String, dynamic>> recuperarClave(String correo) async {
    final url = Uri.parse('$baseUrl/auth/reset');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': matriculaCapitan,
      },
      body: jsonEncode({'correo': correo}),
    );
    return jsonDecode(response.body);
  }

  // Cambiar clave (requiere token)
  static Future<Map<String, dynamic>> cambiarClave(
    String claveActual,
    String claveNueva,
  ) async {
    final url = Uri.parse('$baseUrl/auth/cambiar-clave');
    final headers = await getAuthHeaders();
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode({
        'clave_actual': claveActual,
        'clave_nueva': claveNueva,
      }),
    );
    return jsonDecode(response.body);
  }

  // Logout
  static Future<void> logout() async {
    final url = Uri.parse('$baseUrl/auth/logout');
    final headers = await getAuthHeaders();
    await http.post(url, headers: headers);
    await SessionManager.clearSession();
  }

  // Helper para futuras llamadas autenticadas
  static Future<Map<String, String>> getAuthHeaders() async {
    final token = await SessionManager.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': token ?? matriculaCapitan,
    };
  }
}
