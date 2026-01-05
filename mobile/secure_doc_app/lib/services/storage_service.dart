// lib/services/storage_service.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _storage = FlutterSecureStorage();

  // Clés de stockage
  static const String _keyToken = 'auth_token';
  static const String _keyPrivateKey = 'private_key';
  static const String _keyEmail = 'user_email';
  static const String _keyPublicKey = 'public_key';

  // Sauvegarder le token JWT
  Future<void> saveToken(String token) async {
    await _storage.write(key: _keyToken, value: token);
  }

  // Récupérer le token
  Future<String?> getToken() async {
    return await _storage.read(key: _keyToken);
  }

  // Supprimer le token (déconnexion)
  Future<void> deleteToken() async {
    await _storage.delete(key: _keyToken);
  }

  // Sauvegarder la clé privée (en clair ici, mais elle est chiffrée avec le mot de passe côté client)
  Future<void> savePrivateKey(String privateKey) async {
    await _storage.write(key: _keyPrivateKey, value: privateKey);
  }

  // Récupérer la clé privée
  Future<String?> getPrivateKey() async {
    return await _storage.read(key: _keyPrivateKey);
  }

  // Sauvegarder les infos utilisateur
  Future<void> saveUserInfo(String email, String publicKey) async {
    await _storage.write(key: _keyEmail, value: email);
    await _storage.write(key: _keyPublicKey, value: publicKey);
  }

  // Récupérer les infos utilisateur
  Future<Map<String, String?>> getUserInfo() async {
    return {
      'email': await _storage.read(key: _keyEmail),
      'publicKey': await _storage.read(key: _keyPublicKey),
    };
  }

  Future<String?> getPublicKey() async {
    return await _storage.read(key: _keyPublicKey);
  }

  Future<void> savePublicKey(String publicKey) async {
    await _storage.write(key: _keyPublicKey, value: publicKey);
  }

  // Effacer toutes les données (déconnexion totale)
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}