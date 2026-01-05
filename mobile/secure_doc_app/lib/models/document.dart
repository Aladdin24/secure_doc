// lib/models/document.dart
class Document {
  final String id;
  final String filename;
  final String mimeType;
  final String uploadedBy;
  final DateTime uploadedAt;
  final String fileHash;
  final String signature;
  final String storagePath;

  Document({
    required this.id,
    required this.filename,
    required this.mimeType,
    required this.uploadedBy,
    required this.uploadedAt,
    required this.fileHash,
    required this.signature,
    required this.storagePath,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'],
      filename: json['filename'],
      mimeType: json['mime_type'],
      uploadedBy: json['uploaded_by'],
      uploadedAt: DateTime.parse(json['uploaded_at']),
      fileHash: json['file_hash'],
      signature: json['signature'],
      storagePath: json['storage_path'],
    );
  }
}