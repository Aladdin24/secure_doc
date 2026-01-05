// lib/services/upload_service.dart
//import 'dart:convert';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:secure_doc_app/core/constants.dart';
import 'package:secure_doc_app/core/api_client.dart';
import 'package:secure_doc_app/services/storage_service.dart';
//import 'package:secure_doc_app/services/local_crypto_service.dart';

class UploadService {
  final ApiClient _apiClient;
  // ignore: unused_field
  final SecureStorageService _storage;

  UploadService(this._apiClient, this._storage);

  Future<void> registerPublicKey(String publicKeyPem) async {
    await _apiClient.post(
      '/accounts/users/public-key/',
      {
        'public_key': publicKeyPem,
      },
    );
  }

  // 1. Sélectionner un fichier
  Future<PlatformFile?> pickFile() async {
    final result = await FilePicker.platform.pickFiles();
    return result?.files.first;
  }

  // 2. Préparer l'upload (obtenir URL MinIO)
  Future<Map<String, String>> prepareUpload(String filename) async {
    final response = await _apiClient.post(ApiConstants.prepareUpload, {'filename': filename});
    return {
      'uploadUrl': response['upload_url'],
      'storagePath': response['storage_path'],
    };
  }

  // 3. Chiffrer le fichier
  Encrypted encryptFile(Uint8List fileBytes) {
    final key = Key.fromSecureRandom(32); // AES-256 = 32 octets = 256 bits
    final iv = IV.fromLength(16);
    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    return encrypter.encryptBytes(fileBytes, iv: iv);
  }

  // 4. Calculer le hash
  String computeHash(Uint8List fileBytes) {
    return sha256.convert(fileBytes).toString();
  }

  // 5. Signer le hash (simplifié - à améliorer avec PointyCastle)
  String signHash(String hash, String privateKeyPem) {
    // ⚠️ Pour le MVP, on retourne un placeholder
    // En vrai : utiliser PointyCastle pour signer avec RSA
    return 'signature_placeholder';
  }

  // 6. Chiffrer la clé AES avec une clé publique
  String encryptAesKey(String aesKey, String publicKeyPem) {
    // ⚠️ Implémentation simplifiée
    // En vrai : utiliser PointyCastle pour chiffrer avec RSA
    return 'encrypted_key_placeholder';
  }

  // 7. Upload vers MinIO
  Future<void> uploadToMinio(String uploadUrl, Uint8List encryptedFile) async {
    await http.put(Uri.parse(uploadUrl), body: encryptedFile);
  }

  // 8. Confirmer l'upload
  Future<void> confirmUpload({
    required String storagePath,
    required String filename,
    required String fileHash,
    required String signature,
    required String mimeType,
    String? categoryId,
    required List<Map<String, String>> sharedWith, // [{user_id, encrypted_aes_key}]
    required String ownerEncryptedAesKey,
  }) async {
    final payload = <String, dynamic>{
      'storage_path': storagePath,
      'filename': filename,
      'file_hash': fileHash,
      'signature': signature,
      'mime_type': mimeType,
      'shared_with': sharedWith,
      'owner_encrypted_aes_key': ownerEncryptedAesKey,
    };
    if (categoryId != null) payload['category_id'] = categoryId;
    await _apiClient.post(ApiConstants.confirmUpload, payload);
  }
}