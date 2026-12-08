import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/session_manager.dart';

class ApiService {
  // ⚠️ CAMBIA ESTO por la matrícula real del capitán del equipo
  static const String matriculaCapitan = '20240000';
  static const String baseUrl = 'https://factura.ia3x.com/apix';

  // Login: devuelve el token si es exitoso, o null si falla
  static Future<String?> login(String correo, String clave) async {
    // Guardamos la matrícula para usarla en el header
    await SessionManager.saveMatricula(matriculaCapitan);

    final url = Uri.parse('$baseUrl/auth/login');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': matriculaCapitan, // Antes del login va la matrícula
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
    // Si falla, devolvemos null (luego mejoraremos el manejo de errores)
    return null;
  }

  // Helper para futuras llamadas autenticadas
  static Future<Map<String, String>> getAuthHeaders() async {
    final token = await SessionManager.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization':
          token ??
          matriculaCapitan, // Si hay token, lo usa; si no, la matrícula
    };
  }
}
