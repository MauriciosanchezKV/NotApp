import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static final String baseUrl = 'http://192.168.20.15:3000';
  static String? token;

  static Future<String?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      if (response.statusCode == 200) {
        token = jsonDecode(response.body)['token'];
        return null;
      } else {
        return jsonDecode(response.body)['message'] ?? 'Error de login';
      }
    } catch (e) {
      return 'Error de conexión';
    }
  }

  static Future<String?> register(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      if (response.statusCode == 201) {
        return null;
      } else {
        return jsonDecode(response.body)['message'] ?? 'Error de registro';
      }
    } catch (e) {
      return 'Error de conexión';
    }
  }

  static Future<List<Map<String, dynamic>>> getNotes() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/notes'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(jsonDecode(response.body));
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  static Future<String> addNote(Map<String, dynamic> note) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/notes'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(note),
      );
      if (response.statusCode == 201) return 'Nota agregada';
      return 'Error al agregar nota';
    } catch (e) {
      return 'Error de conexión';
    }
  }
}
