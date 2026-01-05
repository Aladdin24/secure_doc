// lib/core/api_client.dart
import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiClient {
  final String baseUrl;
  String? _token;

  ApiClient(this.baseUrl);

  void setToken(String token) => _token = token;
  void clearToken() => _token = null;

  Future<Map<String, dynamic>> _handleRequest(
    Future<http.Response> Function() request,
  ) async {
    final response = await request();
    final body = response.body.isNotEmpty ? json.decode(response.body) : {};

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    } else {
      throw Exception(body['error'] ?? 'Erreur réseau');
    }
  }

  Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data) {
    return _handleRequest(() => http.post(
          Uri.parse('$baseUrl$endpoint'),
          headers: {
            'Content-Type': 'application/json',
            if (_token != null) 'Authorization': 'Bearer $_token'
          },
          body: json.encode(data),
        ));
  }

  Future<Map<String, dynamic>> get(String endpoint) {
    return _handleRequest(() => http.get(
          Uri.parse('$baseUrl$endpoint'),
          headers: {
            if (_token != null) 'Authorization': 'Bearer $_token'
          },
        ));
  }

  Future<Map<String, dynamic>> delete(String endpoint) {
    return _handleRequest(() => http.delete(
          Uri.parse('$baseUrl$endpoint'),
          headers: {
            if (_token != null) 'Authorization': 'Bearer $_token'
          },
        ));
  }
}