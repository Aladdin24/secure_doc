// lib/core/constants.dart
class ApiConstants {
  // static const String baseUrl = 'http://10.0.2.2:8000/api'; // Android emulator
  // static const String baseUrl = 'http://localhost:8000/api'; // iOS Simulator
  static const String baseUrl = 'http://127.0.0.1:8000/api';   // Web-chrome
  //static const String baseUrl = 'http://10.164.214.107/api'; // Android physical device


  // Auth
  static const String login = '/token/';
  static const String profile = '/accounts/profile/';
  static const String changePassword = '/accounts/password/change/';
  static const String activateAccount = '/accounts/activate/';
  static const String publicKeys = '/accounts/users/public-key/';

  // Documents
  static const String listDocuments = '/documents/list/';
  static const String prepareUpload = '/documents/upload/prepare/';
  static const String confirmUpload = '/documents/upload/confirm/';
  static const String downloadDocument = '/documents/download/';
  static const String shareDocument = '/documents/share/';
  static const String deleteDocument = '/documents/delete/';
  static const String listCategories = '/documents/categories/';
  static const String listUsers = '/documents/users/';
}