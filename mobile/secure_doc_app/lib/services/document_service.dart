// lib/services/document_service.dart
// import 'package:http/http.dart' as http;
// import 'dart:convert';
import '../models/document.dart';
import '../core/constants.dart';
import '../core/api_client.dart'; // Assure-toi d'avoir un client avec token

class DocumentService {
  final ApiClient _client;

  DocumentService(this._client);

  Future<Map<String, List<Document>>> getDocuments() async {
    final response = await _client.get(ApiConstants.listDocuments);
    
    // Convertit la réponse JSON en Map<String, List<Document>>
    final Map<String, List<Document>> documents = {};
    response.forEach((category, docs) {
      documents[category] = (docs as List).map((doc) => Document.fromJson(doc)).toList();
    });
    return documents;
  }
}