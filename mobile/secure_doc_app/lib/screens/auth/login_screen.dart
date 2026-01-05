// lib/screens/auth/login_screen.dart
import 'package:flutter/material.dart';
import 'package:secure_doc_app/core/api_client.dart';
import 'package:secure_doc_app/core/constants.dart';
import 'package:secure_doc_app/screens/dashboard/dashboard_screen.dart';
import 'package:secure_doc_app/services/storage_service.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final client = ApiClient(ApiConstants.baseUrl);
      final response = await client.post(ApiConstants.login, {
        'email': _emailController.text,
        'password': _passwordController.text,
      });

      final token = response['access'];
      final storage = SecureStorageService();
      await storage.saveToken(token);

      // Redirige vers le dashboard
     Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DashboardScreen()));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Connexion')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(labelText: 'Email'),
                validator: (v) => v!.isEmpty ? 'Requis' : null,
              ),
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(labelText: 'Mot de passe'),
                obscureText: true,
                validator: (v) => v!.isEmpty ? 'Requis' : null,
              ),
              ElevatedButton(
                onPressed: _isLoading ? null : _login,
                child: _isLoading ? CircularProgressIndicator() : Text('Se connecter'),
              )
            ],
          ),
        ),
      ),
    );
  }
}