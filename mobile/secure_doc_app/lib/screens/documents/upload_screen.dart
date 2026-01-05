// lib/screens/documents/upload_screen.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:mime/mime.dart';
import 'package:secure_doc_app/core/constants.dart';
import 'package:secure_doc_app/services/upload_service.dart';
import 'package:secure_doc_app/core/api_client.dart';
import 'package:secure_doc_app/services/storage_service.dart';
import 'package:secure_doc_app/services/local_crypto_service.dart';


class UploadScreen extends StatefulWidget {
  @override
  _UploadScreenState createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  late UploadService _uploadService;
  PlatformFile? _selectedFile;
  bool _isLoading = false;
  // ignore: unused_field
  List<User> _users = []; // Pour le partage

  @override
  void initState() {
    super.initState();
    _initUploadService();
  }

  Future<void> _initUploadService() async {
    final storage = SecureStorageService();
    final token = await storage.getToken();

    final client = ApiClient(ApiConstants.baseUrl);

    if (token == null) {
      throw Exception('Utilisateur non authentifié');
    }

    client.setToken(token); // ✅ CRUCIAL

    _uploadService = UploadService(client, storage);
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    // À implémenter : appel à /documents/users/
  }

  Future<void> _pickAndUpload() async {
    final file = await _uploadService.pickFile();
    if (file == null) return;

    setState(() {
      _selectedFile = file;
      _isLoading = true;
    });

    try {
      // 1. Lire le fichier
      final fileBytes = file.bytes ?? await _readFileFromPath(file.path!);

      // 2. Préparer l'upload
      final prep = await _uploadService.prepareUpload(file.name);

      // 3. Chiffrer
      final encryptedFile = _uploadService.encryptFile(fileBytes);

      // 4. Hash & signature
      final fileHash = _uploadService.computeHash(fileBytes);
      final privateKey = await _getPrivateKey(); // À implémenter
      final signature = _uploadService.signHash(fileHash, privateKey);

      // 5. Générer clé AES
      // ignore: unused_local_variable
      final aesKey = LocalCryptoService.generateAesKey(); // À générer proprement

      // 6. Chiffrer clé AES pour chaque destinataire
      final sharedWith = <Map<String, String>>[];
      // ... (à compléter avec la liste des utilisateurs sélectionnés)

      // 7. Upload vers MinIO
      await _uploadService.uploadToMinio(prep['uploadUrl']!, encryptedFile.bytes);

      // 8. Confirmer
      final mimeType = lookupMimeType(file.name) ?? 'application/octet-stream';
      
      await _uploadService.confirmUpload(
        storagePath: prep['storagePath']!,
        filename: file.name,
        fileHash: fileHash,
        signature: signature,
        mimeType: mimeType,
        sharedWith: sharedWith,
        ownerEncryptedAesKey: 'clé_chiffrée_pour_moi',
      );

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Document uploadé !')));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<String> _getPrivateKey() async {
    final password = await _askForPassword();
    final storage = SecureStorageService();

    String? encryptedPrivateKey = await storage.getPrivateKey();

    // 🔐 PREMIÈRE FOIS / NOUVEL APPAREIL
    if (encryptedPrivateKey == null) {
      // 1. Générer une paire de clés
      final keyPair = LocalCryptoService.generateKeyPair();

      // 2. Chiffrer la clé privée avec le mot de passe
      final encrypted = LocalCryptoService.encryptPrivateKey(
        keyPair.privateKey,
        password,
      );

      // 3. Sauvegarder localement
      await storage.savePrivateKey(encrypted);

      // 4. Sauvegarder la clé publique côté serveur
      await _uploadService.registerPublicKey(keyPair.publicKey);

      return keyPair.privateKey;
    }

    // 🔁 CAS NORMAL
    return LocalCryptoService.decryptPrivateKey(
      encryptedPrivateKey,
      password,
    );
  }


  Future<String> _askForPassword() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Mot de passe requis'),
        content: TextField(
          controller: controller,
          obscureText: true,
          decoration: InputDecoration(hintText: 'Votre mot de passe'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, controller.text);
            },
            child: Text('OK'),
          )
        ],
      ),
    );
    
    if (result == null || result.isEmpty) {
      throw Exception('Le mot de passe est requis');
    }
    
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Uploader un document')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _pickAndUpload,
              icon: Icon(Icons.file_upload),
              label: Text(_selectedFile?.name ?? 'Sélectionner un fichier'),
            ),
            if (_isLoading) CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }

  Future<Uint8List> _readFileFromPath(String filePath) async {
    final ioFile = File(filePath);
    return await ioFile.readAsBytes();
  }
}

class User {
  final String id;
  final String email;
  User(this.id, this.email);
}