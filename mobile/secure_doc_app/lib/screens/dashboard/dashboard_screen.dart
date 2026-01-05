// lib/screens/dashboard/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:secure_doc_app/models/document.dart';
import 'package:secure_doc_app/services/document_service.dart';
import 'package:secure_doc_app/core/api_client.dart';
import 'package:secure_doc_app/core/constants.dart';
import 'package:secure_doc_app/services/storage_service.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late ApiClient _apiClient;
  late DocumentService _documentService;
  Map<String, List<Document>> _documents = {};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initClient();
    _loadDocuments();
  }

  Future<void> _initClient() async {
    final storage = SecureStorageService(); // À importer
    final token = await storage.getToken();
    _apiClient = ApiClient(ApiConstants.baseUrl);
    if (token != null) {
      _apiClient.setToken(token);
    }
    _documentService = DocumentService(_apiClient);
  }

  Future<void> _loadDocuments() async {
    setState(() => _isLoading = true);
    try {
      final docs = await _documentService.getDocuments();
      setState(() {
        _documents = docs;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('SecureDoc'),
        actions: [
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () {
              // Ouvre l'écran de profil
              Navigator.pushNamed(context, '/profile');
            },
          ),
        ],
      ),
       // UPLOAD
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.upload_file),
        onPressed: () async {
          await Navigator.pushNamed(context, '/upload');
          _loadDocuments(); // rafraîchir après upload
        },
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Erreur: $_error'))
              : _documents.isEmpty
                  ? Center(child: Text('Aucun document'))
                  : RefreshIndicator(
                      onRefresh: _loadDocuments,
                      child: ListView.builder(
                        itemCount: _documents.length,
                        itemBuilder: (context, index) {
                          final category = _documents.keys.elementAt(index);
                          final docs = _documents[category]!;
                          return _buildCategorySection(category, docs);
                        },
                      ),
                    ),
    );
  }

  Widget _buildCategorySection(String category, List<Document> documents) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            category,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        ...documents.map((doc) => _buildDocumentCard(doc)).toList(),
      ],
    );
  }

  Widget _buildDocumentCard(Document doc) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: _getFileTypeIcon(doc.mimeType),
        title: Text(doc.filename),
        subtitle: Text('Par ${doc.uploadedBy} • ${_formatDate(doc.uploadedAt)}'),
        onTap: () {
          // Navigue vers le visualiseur
          Navigator.pushNamed(
            context,
            '/document_view',
            arguments: doc,
          );
        },
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }

  Widget _getFileTypeIcon(String mimeType) {
    if (mimeType.contains('pdf')) return Icon(Icons.picture_as_pdf, color: Colors.red);
    if (mimeType.contains('image')) return Icon(Icons.image, color: Colors.green);
    if (mimeType.contains('word') || mimeType.contains('document')) return Icon(Icons.article, color: Colors.blue);
    return Icon(Icons.description, color: Colors.grey);
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}