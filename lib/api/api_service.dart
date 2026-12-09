import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../utils/session_manager.dart';
import '../models/cliente.dart';
import '../models/producto.dart';
import '../models/factura.dart';

class ApiService {
  static const String matriculaCapitan = '20220122';
  static const String baseUrl = 'https://factura.ia3x.com/apix';

  // ========== MÓDULO I: SESIÓN ==========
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

  static Future<Map<String, dynamic>> registro(
    String correo,
    String clave,
    String nombre,
    String apellido,
  ) async {
    final url = Uri.parse('$baseUrl/usuarios');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': matriculaCapitan,
      },
      body: jsonEncode({
        'correo': correo,
        'clave': clave,
        'nombre': nombre,
        'apellido': apellido,
      }),
    );
    return jsonDecode(response.body);
  }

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

  static Future<void> logout() async {
    final url = Uri.parse('$baseUrl/auth/logout');
    final headers = await getAuthHeaders();
    await http.post(url, headers: headers);
    await SessionManager.clearSession();
  }

  static Future<Map<String, String>> getAuthHeaders() async {
    final token = await SessionManager.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': token ?? matriculaCapitan,
    };
  }

  // ========== MÓDULO II: CLIENTES Y PRODUCTOS ==========
  static Future<List<Cliente>> getClientes() async {
    final url = Uri.parse('$baseUrl/clientes');
    final headers = await getAuthHeaders();
    final response = await http.get(url, headers: headers);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['ok'] == true && data['clientes'] != null) {
        return (data['clientes'] as List)
            .map((e) => Cliente.fromJson(e))
            .toList();
      }
    }
    return [];
  }

  static Future<List<Producto>> getProductos() async {
    final url = Uri.parse('$baseUrl/productos');
    final headers = await getAuthHeaders();
    final response = await http.get(url, headers: headers);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['ok'] == true && data['productos'] != null) {
        return (data['productos'] as List)
            .map((e) => Producto.fromJson(e))
            .toList();
      }
    }
    return [];
  }

  static Future<Map<String, dynamic>> crearCliente({
    required String nombre,
    required String rnc,
    String? correo,
  }) async {
    final url = Uri.parse('$baseUrl/clientes');
    final headers = await getAuthHeaders();
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode({
        'nombre': nombre,
        'rnc': rnc,
        if (correo != null && correo.isNotEmpty) 'correo': correo,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> editarCliente({
    required String id,
    required String nombre,
    required String rnc,
    String? correo,
  }) async {
    final url = Uri.parse('$baseUrl/clientes/$id');
    final headers = await getAuthHeaders();
    final response = await http.put(
      url,
      headers: headers,
      body: jsonEncode({
        'nombre': nombre,
        'rnc': rnc,
        if (correo != null && correo.isNotEmpty) 'correo': correo,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<bool> eliminarCliente(String id) async {
    final url = Uri.parse('$baseUrl/clientes/$id');
    final headers = await getAuthHeaders();
    final response = await http.delete(url, headers: headers);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['ok'] == true;
    }
    return false;
  }

  static Future<Map<String, dynamic>> crearProducto({
    required String nombre,
    required double precio,
    double tasaItbis = 18.0,
  }) async {
    final url = Uri.parse('$baseUrl/productos');
    final headers = await getAuthHeaders();
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode({
        'nombre': nombre,
        'precio': precio,
        'tasa_itbis': tasaItbis,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> editarProducto({
    required String id,
    required String nombre,
    required double precio,
    double tasaItbis = 18.0,
  }) async {
    final url = Uri.parse('$baseUrl/productos/$id');
    final headers = await getAuthHeaders();
    final response = await http.put(
      url,
      headers: headers,
      body: jsonEncode({
        'nombre': nombre,
        'precio': precio,
        'tasa_itbis': tasaItbis,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<bool> eliminarProducto(String id) async {
    final url = Uri.parse('$baseUrl/productos/$id');
    final headers = await getAuthHeaders();
    final response = await http.delete(url, headers: headers);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['ok'] == true;
    }
    return false;
  }

  // ========== MÓDULO III: FACTURAS ==========
  static Future<Map<String, dynamic>> calcularFactura({
    required String tipoEcf,
    required List<Map<String, dynamic>> items,
  }) async {
    final url = Uri.parse('$baseUrl/facturas/calcular');
    final headers = await getAuthHeaders();
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode({'tipo_ecf': tipoEcf, 'items': items}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> emitirFactura({
    required String tipoEcf,
    required double latitud,
    required double longitud,
    required List<Map<String, dynamic>> items,
  }) async {
    final url = Uri.parse('$baseUrl/facturas');
    final headers = await getAuthHeaders();
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode({
        'tipo_ecf': tipoEcf,
        'latitud': latitud,
        'longitud': longitud,
        'items': items,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Factura?> consultarEstadoFactura(String facturaId) async {
    final url = Uri.parse('$baseUrl/facturas/$facturaId/estado');
    final headers = await getAuthHeaders();
    final response = await http.get(url, headers: headers);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['ok'] == true && data['factura'] != null) {
        return Factura.fromJson(data['factura']);
      }
    }
    return null;
  }

  // ========== MÓDULO IV: MIS FACTURAS ==========
  static Future<List<Factura>> getFacturas() async {
    final url = Uri.parse('$baseUrl/facturas');
    final headers = await getAuthHeaders();
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['ok'] == true && data['facturas'] != null) {
        return (data['facturas'] as List)
            .map((e) => Factura.fromJson(e))
            .toList();
      }
    }
    return [];
  }

  static Future<Factura?> getFacturaDetalle(String id) async {
    final url = Uri.parse('$baseUrl/facturas/$id');
    final headers = await getAuthHeaders();
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['ok'] == true && data['factura'] != null) {
        return Factura.fromJson(data['factura']);
      }
    }
    return null;
  }

  // ========== MÓDULO V: ESTADÍSTICAS ==========
  static Future<Map<String, dynamic>?> getEstadisticas() async {
    final url = Uri.parse('$baseUrl/estadisticas');
    final headers = await getAuthHeaders();
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['ok'] == true) {
        return data;
      }
    }
    return null;
  }

  // ========== MÓDULO VI: ADJUNTAR FOTO A FACTURA ==========
  static Future<Map<String, dynamic>> adjuntarFotoFactura(
      String facturaId, File file) async {
    final url = Uri.parse('$baseUrl/facturas/$facturaId/adjuntos');
    final headers = await getAuthHeaders();
    // Quitamos el Content-Type para que http ponga el multipart automáticamente
    headers.remove('Content-Type');

    final request = http.MultipartRequest('POST', url);
    request.headers.addAll(headers);
    request.files.add(await http.MultipartFile.fromPath('archivo', file.path));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return jsonDecode(response.body);
  }

  // ========== MÓDULO VII: NOTICIAS ==========
  static Future<List<Map<String, dynamic>>> getNoticias() async {
    final url = Uri.parse('$baseUrl/noticias');
    final headers = await getAuthHeaders();
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['ok'] == true && data['noticias'] != null) {
        return (data['noticias'] as List).cast<Map<String, dynamic>>();
      }
    }
    return [];
  }
}
