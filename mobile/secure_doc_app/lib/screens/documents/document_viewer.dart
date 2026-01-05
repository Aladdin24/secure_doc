// lib/screens/documents/document_viewer.dart
import 'package:flutter/material.dart';
import 'package:secure_doc_app/models/document.dart';

class DocumentViewerScreen extends StatelessWidget {
  final Document document;

  const DocumentViewerScreen({Key? key, required this.document}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(document.filename)),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hash: ${document.fileHash}'),
            SizedBox(height: 8),
            Text('Signature: ${document.signature}'),
            SizedBox(height: 8),
            Text('Uploadé par: ${document.uploadedBy}'),
            SizedBox(height: 8),
            Text('Date: ${document.uploadedAt}'),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Télécharger le document (à implémenter)
                _downloadDocument(context, document);
              },
              child: Text('Télécharger'),
            ),
          ],
        ),
      ),
    );
  }

  void _downloadDocument(BuildContext context, Document doc) {
    // À implémenter dans la prochaine étape
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fonctionnalité à venir')));
  }
}