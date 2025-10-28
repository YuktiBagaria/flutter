//lib/services/storage_service.dart
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../core/errors/exceptions.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload a file to Firebase Storage
  Future<String> uploadFile({
    required File file,
    required String path,
    Function(double)? onProgress,
  }) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putFile(file);

      // Listen to upload progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        onProgress?.call(progress);
      });

      // Wait for upload to complete
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } on FirebaseException catch (e) {
      if (e.code == 'unauthorized') {
        throw StorageException(
          'Unauthorized access to storage',
          code: 'unauthorized',
        );
      } else if (e.code == 'quota-exceeded') {
        throw StorageException.insufficientSpace();
      }
      throw StorageException.uploadFailed();
    } catch (e) {
      throw StorageException.uploadFailed();
    }
  }

  /// Upload user profile picture
  Future<String> uploadProfilePicture({
    required String userId,
    required File imageFile,
    Function(double)? onProgress,
  }) async {
    final path = 'users/$userId/profile.jpg';
    return await uploadFile(
      file: imageFile,
      path: path,
      onProgress: onProgress,
    );
  }

  /// Upload baby photo
  Future<String> uploadBabyPhoto({
    required String userId,
    required File imageFile,
    required String photoId,
    Function(double)? onProgress,
  }) async {
    final path = 'users/$userId/baby_photos/$photoId.jpg';
    return await uploadFile(
      file: imageFile,
      path: path,
      onProgress: onProgress,
    );
  }

  /// Upload milestone photo
  Future<String> uploadMilestonePhoto({
    required String userId,
    required String milestoneId,
    required File imageFile,
    Function(double)? onProgress,
  }) async {
    final path = 'users/$userId/milestones/$milestoneId.jpg';
    return await uploadFile(
      file: imageFile,
      path: path,
      onProgress: onProgress,
    );
  }

  /// Upload document (PDF, medical records, etc.)
  Future<String> uploadDocument({
    required String userId,
    required File documentFile,
    required String documentName,
    Function(double)? onProgress,
  }) async {
    final extension = documentFile.path.split('.').last;
    final path = 'users/$userId/documents/$documentName.$extension';
    return await uploadFile(
      file: documentFile,
      path: path,
      onProgress: onProgress,
    );
  }

  /// Download a file from Firebase Storage
  Future<File> downloadFile({
    required String url,
    required String savePath,
    Function(double)? onProgress,
  }) async {
    try {
      final ref = _storage.refFromURL(url);
      final file = File(savePath);

      final downloadTask = ref.writeToFile(file);

      // Listen to download progress
      downloadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        onProgress?.call(progress);
      });

      await downloadTask;
      return file;
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') {
        throw StorageException.fileNotFound();
      }
      throw StorageException.downloadFailed();
    } catch (e) {
      throw StorageException.downloadFailed();
    }
  }

  /// Get download URL for a file
  Future<String> getDownloadUrl(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') {
        throw StorageException.fileNotFound();
      }
      throw StorageException('Failed to get download URL: ${e.message}');
    } catch (e) {
      throw StorageException('Failed to get download URL: ${e.toString()}');
    }
  }

  /// Delete a file from Firebase Storage
  Future<void> deleteFile(String path) async {
    try {
      final ref = _storage.ref().child(path);
      await ref.delete();
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') {
        throw StorageException.fileNotFound();
      }
      throw StorageException('Failed to delete file: ${e.message}');
    } catch (e) {
      throw StorageException('Failed to delete file: ${e.toString()}');
    }
  }

  /// Delete user profile picture
  Future<void> deleteProfilePicture(String userId) async {
    final path = 'users/$userId/profile.jpg';
    await deleteFile(path);
  }

  /// Delete all user files
  Future<void> deleteAllUserFiles(String userId) async {
    try {
      final ref = _storage.ref().child('users/$userId');
      final listResult = await ref.listAll();

      // Delete all files
      for (var item in listResult.items) {
        await item.delete();
      }

      // Recursively delete subdirectories
      for (var prefix in listResult.prefixes) {
        await _deleteDirectory(prefix);
      }
    } catch (e) {
      throw StorageException('Failed to delete user files: ${e.toString()}');
    }
  }

  /// Helper method to recursively delete directories
  Future<void> _deleteDirectory(Reference ref) async {
    final listResult = await ref.listAll();

    for (var item in listResult.items) {
      await item.delete();
    }

    for (var prefix in listResult.prefixes) {
      await _deleteDirectory(prefix);
    }
  }

  /// Get file metadata
  Future<FullMetadata> getFileMetadata(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.getMetadata();
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') {
        throw StorageException.fileNotFound();
      }
      throw StorageException('Failed to get file metadata: ${e.message}');
    } catch (e) {
      throw StorageException('Failed to get file metadata: ${e.toString()}');
    }
  }

  /// List all files in a directory
  Future<List<String>> listFiles(String directoryPath) async {
    try {
      final ref = _storage.ref().child(directoryPath);
      final listResult = await ref.listAll();

      final fileUrls = <String>[];
      for (var item in listResult.items) {
        final url = await item.getDownloadURL();
        fileUrls.add(url);
      }

      return fileUrls;
    } catch (e) {
      throw StorageException('Failed to list files: ${e.toString()}');
    }
  }
}