// lib/services/crypto_service.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart';
import 'package:pointycastle/api.dart';
import 'package:pointycastle/asymmetric/api.dart';
import 'package:pointycastle/asymmetric/rsa.dart';
import 'package:pointycastle/key_generators/api.dart';
import 'package:pointycastle/key_generators/rsa_key_generator.dart';
import 'package:pointycastle/random/fortuna_random.dart';
import 'package:crypto/crypto.dart';

class CryptoService {
  // Génère une paire de clés RSA
  static Map<String, String> generateKeyPair() {
    final keyGen = RSAKeyGenerator();
    keyGen.init(ParametersWithRandom(
      RSAKeyGeneratorParameters(BigInt.parse('65537'), 2048, 64),
      FortunaRandom(),
    ));
    final keyPair = keyGen.generateKeyPair();

    final publicPem = _encodePublicKey(keyPair.publicKey as RSAPublicKey);
    final privatePem = _encodePrivateKey(keyPair.privateKey as RSAPrivateKey);

    return {'publicKey': publicPem, 'privateKey': privatePem};
  }

  // Chiffre une clé AES avec une clé publique (RSA)
  static String encryptAesKeyWithRsa(String aesKey, String publicKeyPem) {
    final publicKey = _decodePublicKey(publicKeyPem);
    final cipher = RSAEngine()..init(true, PublicKeyParameter<RSAPublicKey>(publicKey));
    final encrypted = cipher.process(Uint8List.fromList(utf8.encode(aesKey)));
    return base64Encode(encrypted);
  }

  // Déchiffre une clé AES avec une clé privée (RSA)
  static String decryptAesKeyWithRsa(String encryptedAesKey, String privateKeyPem) {
    final privateKey = _decodePrivateKey(privateKeyPem);
    final cipher = RSAEngine()..init(false, PrivateKeyParameter<RSAPrivateKey>(privateKey));
    final decrypted = cipher.process(base64Decode(encryptedAesKey));
    return utf8.decode(decrypted);
  }

  // Chiffre un fichier avec AES
  static Encrypted encryptFile(Uint8List fileData, String aesKey) {
    final key = Key.fromUtf8(aesKey.padRight(32)); // AES-256
    final iv = IV.fromLength(16);
    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    return encrypter.encryptBytes(fileData, iv: iv);
  }

  // Déchiffre un fichier avec AES
  static List<int> decryptFile(Encrypted encryptedFile, String aesKey) {
    final key = Key.fromUtf8(aesKey.padRight(32));
    final iv = IV.fromLength(16);
    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    return encrypter.decryptBytes(encryptedFile, iv: iv);
  }

  // Signe un hash avec la clé privée
  static String signData(String data, String privateKeyPem) {
    // Implémentation simplifiée - à compléter avec PointyCastle
    // Pour le MVP, on peut utiliser une lib comme `rsa` ou déléguer à WebCrypto en Web
    throw UnimplementedError('Signature RSA non implémentée');
  }

  // Calcule SHA-256
  static String sha256Hash(Uint8List data) {
    return sha256.convert(data).toString();
  }

  // Helpers PEM (à implémenter avec PointyCastle)
  static String _encodePublicKey(RSAPublicKey key) => "-----BEGIN PUBLIC KEY-----\n..."; // Simplifié
  static RSAPublicKey _decodePublicKey(String pem) => throw UnimplementedError();
  static String _encodePrivateKey(RSAPrivateKey key) => "-----BEGIN PRIVATE KEY-----\n...";
  static RSAPrivateKey _decodePrivateKey(String pem) => throw UnimplementedError();
}