import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;

class FirebaseStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload a file to Firebase Storage
  /// [file] - The file to upload
  /// [storagePath] - The path in Firebase Storage (e.g., 'profile_images/user_123.jpg')
  /// Returns the download URL of the uploaded file
  Future<String> uploadFile(File file, String storagePath) async {
    try {
      final ref = _storage.ref().child(storagePath);
      final uploadTask = ref.putFile(file);
      
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload file: ${e.toString()}');
    }
  }

  /// Upload bytes data to Firebase Storage
  /// [data] - The bytes data to upload
  /// [storagePath] - The path in Firebase Storage
  /// [contentType] - The MIME type of the file (optional)
  /// Returns the download URL of the uploaded file
  Future<String> uploadBytes(Uint8List data, String storagePath, {String? contentType}) async {
    try {
      final ref = _storage.ref().child(storagePath);
      final metadata = contentType != null ? SettableMetadata(contentType: contentType) : null;
      
      final uploadTask = metadata != null ? ref.putData(data, metadata) : ref.putData(data);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload bytes: ${e.toString()}');
    }
  }

  /// Upload profile image for a user
  /// [file] - The image file to upload
  /// [userId] - The user ID
  /// Returns the download URL of the uploaded image
  Future<String> uploadProfileImage(File file, String userId) async {
    final extension = path.extension(file.path);
    final storagePath = 'profile_images/$userId$extension';
    return uploadFile(file, storagePath);
  }

  /// Upload document file
  /// [file] - The document file to upload
  /// [userId] - The user ID who is uploading
  /// [documentType] - Type of document (e.g., 'leave_documents', 'project_files')
  /// [fileName] - Optional custom file name
  /// Returns the download URL of the uploaded document
  Future<String> uploadDocument(File file, String userId, String documentType, {String? fileName}) async {
    final originalFileName = fileName ?? path.basename(file.path);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final storagePath = 'documents/$documentType/$userId/${timestamp}_$originalFileName';
    return uploadFile(file, storagePath);
  }

  /// Upload project attachment
  /// [file] - The file to upload
  /// [projectId] - The project ID
  /// [uploadedBy] - User ID who is uploading
  /// Returns the download URL of the uploaded file
  Future<String> uploadProjectAttachment(File file, String projectId, String uploadedBy) async {
    final fileName = path.basename(file.path);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final storagePath = 'projects/$projectId/attachments/${timestamp}_$fileName';
    return uploadFile(file, storagePath);
  }

  /// Upload task attachment
  /// [file] - The file to upload
  /// [taskId] - The task ID
  /// [uploadedBy] - User ID who is uploading
  /// Returns the download URL of the uploaded file
  Future<String> uploadTaskAttachment(File file, String taskId, String uploadedBy) async {
    final fileName = path.basename(file.path);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final storagePath = 'tasks/$taskId/attachments/${timestamp}_$fileName';
    return uploadFile(file, storagePath);
  }

  /// Delete a file from Firebase Storage
  /// [storagePath] - The path of the file in Firebase Storage
  Future<void> deleteFile(String storagePath) async {
    try {
      final ref = _storage.ref().child(storagePath);
      await ref.delete();
    } catch (e) {
      throw Exception('Failed to delete file: ${e.toString()}');
    }
  }

  /// Delete a file using its download URL
  /// [downloadUrl] - The download URL of the file
  Future<void> deleteFileByUrl(String downloadUrl) async {
    try {
      final ref = _storage.refFromURL(downloadUrl);
      await ref.delete();
    } catch (e) {
      throw Exception('Failed to delete file by URL: ${e.toString()}');
    }
  }

  /// Get file metadata
  /// [storagePath] - The path of the file in Firebase Storage
  /// Returns the file metadata
  Future<FullMetadata> getFileMetadata(String storagePath) async {
    try {
      final ref = _storage.ref().child(storagePath);
      return await ref.getMetadata();
    } catch (e) {
      throw Exception('Failed to get file metadata: ${e.toString()}');
    }
  }

  /// List files in a directory
  /// [directoryPath] - The directory path in Firebase Storage
  /// [maxResults] - Maximum number of results to return (optional)
  /// Returns a list of file references
  Future<List<Reference>> listFiles(String directoryPath, {int? maxResults}) async {
    try {
      final ref = _storage.ref().child(directoryPath);
      final result = await ref.listAll();
      
      if (maxResults != null && result.items.length > maxResults) {
        return result.items.take(maxResults).toList();
      }
      
      return result.items;
    } catch (e) {
      throw Exception('Failed to list files: ${e.toString()}');
    }
  }

  /// Get download URL for a file
  /// [storagePath] - The path of the file in Firebase Storage
  /// Returns the download URL
  Future<String> getDownloadUrl(String storagePath) async {
    try {
      final ref = _storage.ref().child(storagePath);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to get download URL: ${e.toString()}');
    }
  }

  /// Extract storage path from download URL
  /// [downloadUrl] - The download URL
  /// Returns the storage path
  String getStoragePathFromUrl(String downloadUrl) {
    try {
      final ref = _storage.refFromURL(downloadUrl);
      return ref.fullPath;
    } catch (e) {
      throw Exception('Failed to extract storage path from URL: ${e.toString()}');
    }
  }
}
