// lib/main.dart
import 'package:flutter/material.dart';
import 'package:secure_doc_app/models/document.dart';
import 'package:secure_doc_app/screens/auth/activate_account_screen.dart';
import 'package:secure_doc_app/screens/auth/activation_success_screen.dart';
import 'package:secure_doc_app/screens/auth/login_screen.dart';
import 'package:secure_doc_app/screens/dashboard/dashboard_screen.dart';
import 'package:secure_doc_app/screens/documents/document_viewer.dart';
import 'package:secure_doc_app/screens/documents/upload_screen.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SecureDoc',
      routes: {
        '/activate': (context) => ActivateAccountScreen(
              token: ModalRoute.of(context)!.settings.arguments as String,
              email: 'user@example.com', // À passer dynamiquement
            ),
        '/activation_success': (context) => ActivationSuccessScreen(),
        '/dashboard': (context) => DashboardScreen(),
        '/document_view': (context) => DocumentViewerScreen(
              document: ModalRoute.of(context)!.settings.arguments as Document,
            ),
        '/upload': (context) => UploadScreen(),
      },
      home: LoginScreen(),
    );
  }
}