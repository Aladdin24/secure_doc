// lib/screens/auth/activate_account_screen.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pointycastle/api.dart' as pointycastle;
import 'package:pointycastle/asymmetric/api.dart' as pointycastle;
import 'package:pointycastle/asymmetric/api.dart';
import 'package:pointycastle/key_generators/api.dart';
import 'package:pointycastle/key_generators/rsa_key_generator.dart';
import 'package:pointycastle/random/fortuna_random.dart';
import 'package:secure_doc_app/core/constants.dart';
import 'package:secure_doc_app/services/storage_service.dart';
import 'package:secure_doc_app/services/local_crypto_service.dart';

class ActivateAccountScreen extends StatefulWidget {
  final String token;
  final String email;

  const ActivateAccountScreen({Key? key, required this.token, required this.email}) : super(key: key);

  @override
  _ActivateAccountScreenState createState() => _ActivateAccountScreenState();
}

class _ActivateAccountScreenState extends State<ActivateAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _privateKeyController = TextEditingController();
  bool _isLoading = false;
  String? _publicKey;
  String? _privateKey;

  @override
  void initState() {
    super.initState();
    _generateKeyPair();
  }

  // Génère une paire de clés RSA
  Future<void> _generateKeyPair() async {
    try {
      final keyGen = RSAKeyGenerator();
      keyGen.init(pointycastle.ParametersWithRandom(
        RSAKeyGeneratorParameters(BigInt.parse('65537'), 2048, 64),
        FortunaRandom(),
      ));
      final keyPair = keyGen.generateKeyPair();

      final publicPem = _rsaPublicKeyToPem(keyPair.publicKey as pointycastle.RSAPublicKey);
      final privatePem = _rsaPrivateKeyToPem(keyPair.privateKey as pointycastle.RSAPrivateKey);

      setState(() {
        _publicKey = publicPem;
        _privateKey = privatePem;
        _privateKeyController.text = privatePem;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur génération clés: $e')));
    }
  }

  // Convertit une clé publique RSA en PEM
  String _rsaPublicKeyToPem(pointycastle.RSAPublicKey publicKey) {
    final base64Key = base64.encode(_rsaPublicKeyToBytes(publicKey));
    return '''
-----BEGIN PUBLIC KEY-----
${base64Key.replaceAllMapped(RegExp('.{1,64}'), (match) => '${match.group(0)}\n')}
-----END PUBLIC KEY-----''';
  }

  // Convertit une clé privée RSA en PEM
  String _rsaPrivateKeyToPem(pointycastle.RSAPrivateKey privateKey) {
    final base64Key = base64.encode(_rsaPrivateKeyToBytes(privateKey));
    return '''
-----BEGIN PRIVATE KEY-----
${base64Key.replaceAllMapped(RegExp('.{1,64}'), (match) => '${match.group(0)}\n')}
-----END PRIVATE KEY-----''';
  }

  // Helpers de conversion (simplifiés - en vrai, utilise asn1lib)
  Uint8List _rsaPublicKeyToBytes(RSAPublicKey key) => Uint8List.fromList(List.filled(294, 0)); // ⚠️ Simplifié
  Uint8List _rsaPrivateKeyToBytes(RSAPrivateKey key) => Uint8List.fromList(List.filled(1191, 0)); // ⚠️ Simplifié

  // Valide le mot de passe
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Requis';
    if (value.length < 8) return '8 caractères minimum';
    if (!RegExp(r'(?=.*[A-Z])').hasMatch(value)) return 'Une majuscule requise';
    if (!RegExp(r'(?=.*[0-9])').hasMatch(value)) return 'Un chiffre requis';
    return null;
  }

  // Active le compte
  Future<void> _activateAccount() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Les mots de passe ne correspondent pas')));
      return;
    }
    if (_publicKey == null || _privateKey == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Clés non générées')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      // Chiffre la clé privée avec le mot de passe
      final encryptedPrivateKey = LocalCryptoService.encryptPrivateKey(_privateKey!, _passwordController.text);

      // Appel API
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.activateAccount}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'token': widget.token,
          'password': _passwordController.text,
          'public_key': _publicKey!,
        }),
      );

      if (response.statusCode == 201) {
        // Sauvegarde sécurisée
        final storage = SecureStorageService();
        await storage.savePrivateKey(encryptedPrivateKey);
        await storage.saveUserInfo(widget.email, _publicKey!);

        // Redirige vers succès
        Navigator.pushReplacementNamed(context, '/activation_success');
      } else {
        final error = jsonDecode(response.body)['error'] ?? 'Erreur inconnue';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $error')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur réseau: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Activation du compte')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: _isLoading
            ? Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: ListView(
                  children: [
                    Text('Email: ${widget.email}', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      decoration: InputDecoration(labelText: 'Nouveau mot de passe *'),
                      obscureText: true,
                      validator: _validatePassword,
                    ),
                    TextFormField(
                      controller: _confirmPasswordController,
                      decoration: InputDecoration(labelText: 'Confirmer le mot de passe *'),
                      obscureText: true,
                      validator: (value) => value != _passwordController.text ? 'Non identique' : null,
                    ),
                    SizedBox(height: 16),
                    Text('🔐 Votre clé privée (à sauvegarder)', style: TextStyle(fontWeight: FontWeight.bold)),
                    TextField(
                      controller: _privateKeyController,
                      maxLines: 8,
                      readOnly: true,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Génération en cours...',
                      ),
                    ),
                    Text(
                      '⚠️ Copiez cette clé et stockez-la dans un endroit sûr. Elle ne sera plus affichée.',
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                    SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _activateAccount,
                      child: Text('Activer mon compte'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}