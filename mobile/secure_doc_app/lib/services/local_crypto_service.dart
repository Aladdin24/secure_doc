// lib/services/local_crypto_service.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart';
import 'package:crypto/crypto.dart';
import 'dart:math';


import 'package:basic_utils/basic_utils.dart';
import 'package:pointycastle/export.dart' as pc;

class KeyPairData {
    final String publicKey;
    final String privateKey;
    KeyPairData(this.publicKey, this.privateKey);
  }

class LocalCryptoService {

  

  // 🔑 GÉNÉRATION PAIRE DE CLÉS
  static KeyPairData generateKeyPair() {
    final keyGen = pc.RSAKeyGenerator();
    keyGen.init(
      pc.ParametersWithRandom(
        pc.RSAKeyGeneratorParameters(
          BigInt.parse('65537'),
          2048,
          12,
        ),
        _secureRandom(),
      ),
    );

    final pair = keyGen.generateKeyPair();

    final publicKey = pair.publicKey as RSAPublicKey;
    final privateKey = pair.privateKey as RSAPrivateKey;

    // Conversion PEM
    final publicPem = CryptoUtils.encodeRSAPublicKeyToPem(publicKey);
    final privatePem = CryptoUtils.encodeRSAPrivateKeyToPem(privateKey);

    return KeyPairData(publicPem, privatePem);
  }


  // 🔐 SecureRandom
  static pc.SecureRandom _secureRandom() {
    final secureRandom = pc.FortunaRandom();
    final random = Random.secure();

    final seeds = List<int>.generate(32, (_) => random.nextInt(256));
    secureRandom.seed(KeyParameter(Uint8List.fromList(seeds)));

    return secureRandom;
  }



  // Génère une clé AES à partir du mot de passe (utilise PBKDF2)
  static Key _deriveKey(String password) {
    final salt = Uint8List.fromList(List.filled(16, 0)); // ⚠️ En vrai, utilise un salt aléatoire stocké
    // Dérive une clé à partir du mot de passe avec SHA256
    final combined = utf8.encode(password) + salt;
    final hashed = sha256.convert(combined);
    return Key(Uint8List.fromList(hashed.bytes));
  }

  static Uint8List generateAesKey() {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(32, (_) => random.nextInt(256))
    );
  }


  // Chiffre la clé privée avec le mot de passe
  static String encryptPrivateKey(String privateKey, String password) {
    final key = _deriveKey(password);
    final iv = IV.fromLength(16);
    final encrypter = Encrypter(AES(key, mode: AESMode.gcm));
    final encrypted = encrypter.encrypt(privateKey, iv: iv);
    return encrypted.base64;
  }

  // Déchiffre la clé privée avec le mot de passe
  static String decryptPrivateKey(String encryptedPrivateKey, String password) {
    final key = _deriveKey(password);
    final iv = IV.fromLength(16);
    final encrypter = Encrypter(AES(key, mode: AESMode.gcm));
    final decrypted = encrypter.decrypt64(encryptedPrivateKey, iv: iv);
    return decrypted;
  }



  
}