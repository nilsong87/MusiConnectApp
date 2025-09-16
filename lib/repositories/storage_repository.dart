
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class StorageRepository {
  final FirebaseStorage _storage;

  StorageRepository({FirebaseStorage? storage}) 
      : _storage = storage ?? FirebaseStorage.instance;

  /// Uploads a user's profile image to Firebase Storage.
  /// 
  /// Returns the download URL of the uploaded image.
  Future<String> uploadProfileImage({
    required String uid,
    required File file,
  }) async {
    try {
      // Create a reference to the location you want to upload to
      final ref = _storage.ref('profile_images').child(uid);

      // Upload the file
      final uploadTask = await ref.putFile(file);

      // Get the download URL
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      debugPrint('Erro ao fazer upload da imagem de perfil: $e');
      rethrow;
    }
  }

  Future<String> uploadFile({
    required String folder,
    required File file,
  }) async {
    try {
      final ref = _storage.ref(folder).child(DateTime.now().millisecondsSinceEpoch.toString());
      final uploadTask = await ref.putFile(file);
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      debugPrint('Erro ao fazer upload do arquivo: $e');
      rethrow;
    }
  }
}
