// lib/services/download_service.dart
import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:encrypt/encrypt.dart' hide Signer;
import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pointycastle/export.dart';
import 'package:secure_doc_app/core/constants.dart';
import 'package:secure_doc_app/core/api_client.dart';
import 'package:secure_doc_app/services/storage_service.dart';
import 'package:secure_doc_app/services/local_crypto_service.dart';

class DownloadService {
  final ApiClient _apiClient;
  final SecureStorageService _storage;

  DownloadService(this._apiClient, this._storage);

  // 1. Récupérer les métadonnées
  Future<Map<String, dynamic>> fetchDocumentMetadata(String documentId) async {
    final response = await _apiClient.get('${ApiConstants.downloadDocument}$documentId/');
    return response;
  }

  // 2. Télécharger le fichier chiffré
  Future<Uint8List> downloadEncryptedFile(String downloadUrl) async {
    final response = await http.get(Uri.parse(downloadUrl));
    if (response.statusCode != 200) throw Exception('Erreur téléchargement');
    return response.bodyBytes;
  }

  // 3. Déchiffrer la clé AES avec la clé privée
  Future<String> decryptAesKey(String encryptedAesKeyBase64, String password) async {
    // Récupère la clé privée chiffrée
    final encryptedPrivateKey = await _storage.getPrivateKey();
    if (encryptedPrivateKey == null) throw Exception('Clé privée manquante');

    // 2️⃣ Déchiffre la clé privée (avec ton mot de passe)
    final privateKeyPem = LocalCryptoService.decryptPrivateKey(encryptedPrivateKey, password);

    // 3️⃣ Parse la clé privée PEM
    final parser = RSAKeyParser();
    final RSAPrivateKey privateKey = parser.parse(privateKeyPem) as RSAPrivateKey;

    // 4️⃣ Déchiffre la clé AES
    final cipher = RSAEngine()
      ..init(
        false, // false = déchiffrement
        PrivateKeyParameter<RSAPrivateKey>(privateKey),
      );

    // Conversion base64 -> bytes
    final encryptedBytes = base64.decode(encryptedAesKeyBase64);

    // RSA déchiffrement (attention : peut nécessiter un blocage par taille)
    final decryptedBytes = cipher.process(Uint8List.fromList(encryptedBytes));

    // 5️⃣ Retourne la clé AES en UTF8
    return utf8.decode(decryptedBytes);
  }

  // 4. Déchiffrer le fichier
  Uint8List decryptFile(Uint8List encryptedFile, String aesKey) {
    final key = Key.fromUtf8(aesKey.padRight(32)); // AES-256
    final iv = IV.fromLength(16);
    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    final encrypted = Encrypted(encryptedFile);

    final decryptedList = encrypter.decryptBytes(encrypted, iv: iv);
    return Uint8List.fromList(decryptedList); // Conversion List<int> -> Uint8List
  }


  // 5. Vérifier l'intégrité (hash)
  bool verifyHash(Uint8List originalFile, String expectedHash) {
    final actualHash = sha256.convert(originalFile).toString();
    return actualHash == expectedHash;
  }

  // 6. Vérifier la signature
  Future<bool> verifySignature(String fileHash, String signatureBase64, String publicKeyPem) async {
    try {
      // 1️⃣ Parse la clé publique PEM
      final parser = RSAKeyParser();
      final RSAPublicKey publicKey = parser.parse(publicKeyPem) as RSAPublicKey;

      // 2️⃣ Créer le vérificateur de signature (SHA-256 + RSA)
      final signer = Signer('SHA-256/RSA');

      // 3️⃣ Initialiser le vérificateur avec la clé publique
      signer.init(false, PublicKeyParameter<RSAPublicKey>(publicKey)); // false = vérification

      // 4️⃣ Convertir la signature en bytes
      final signatureBytes = base64.decode(signatureBase64);

      // 5️⃣ Convertir le hash du fichier en bytes
      final hashBytes = utf8.encode(fileHash);

      // 6️⃣ Vérifier la signature
      return signer.verifySignature(Uint8List.fromList(hashBytes), RSASignature(signatureBytes));
    } catch (e) {
      print('Erreur vérification signature: $e');
      return false;
    }
  }

  // 7. Sauvegarder localement (optionnel)
  Future<File> saveFileLocally(Uint8List fileData, String filename) async {
    final appDir = await getApplicationDocumentsDirectory();
    final file = File('${appDir.path}/$filename');
    await file.writeAsBytes(fileData);
    return file;
  }
}