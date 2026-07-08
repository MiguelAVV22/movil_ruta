import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ApiService {
  // Use 10.0.2.2 for Android Emulator, 127.0.0.1 for iOS/Web/Desktop/Simulator
  static String _customBaseUrl = "";

  static String get baseUrl {
    if (_customBaseUrl.isNotEmpty) {
      return _customBaseUrl;
    }
    if (kIsWeb) {
      return 'http://localhost:8000/api/v1';
    }
    // On Android emulator, 10.0.2.2 maps to host's localhost.
    return defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:8000/api/v1'
        : 'http://127.0.0.1:8000/api/v1';
  }

  static set customBaseUrl(String url) {
    _customBaseUrl = url;
  }

  // Get all lines
  static Future<List<dynamic>> getLineas({String? search}) async {
    final queryParam = search != null && search.isNotEmpty ? '?search=$search' : '';
    final response = await http.get(Uri.parse('$baseUrl/lineas/$queryParam'));
    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Error al cargar líneas');
    }
  }

  // Get specific line details (including routes)
  static Future<Map<String, dynamic>> getLineaDetalle(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/lineas/$id'));
    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Error al cargar detalles de la línea');
    }
  }

  // Get specific line recorrido (coords for map)
  static Future<List<dynamic>> getRecorridoLinea(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/lineas/$id/recorrido'));
    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Error al cargar recorrido de la línea');
    }
  }

  // Get stops (only stop == true by default)
  static Future<List<dynamic>> getPuntos({bool stopOnly = true}) async {
    final response = await http.get(Uri.parse('$baseUrl/puntos/?stop_only=$stopOnly&limit=200'));
    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Error al cargar puntos de parada');
    }
  }

  // Calculate optimal path
  static Future<List<dynamic>> calcularRuta(int origenId, int destinoId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/planificador/calcular'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'origen_id': origenId,
        'destino_id': destinoId,
      }),
    );
    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      final body = json.decode(utf8.decode(response.bodyBytes));
      throw Exception(body['detail'] ?? 'Error al calcular ruta');
    }
  }
}
