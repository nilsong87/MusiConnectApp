
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:musiconnect/features/profile/models/profile_model.dart';
import 'package:flutter/foundation.dart';

class ProfileRepository {
  final FirebaseFirestore _firestore;

  ProfileRepository({FirebaseFirestore? firestore}) 
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Fetches a user's profile from Firestore based on their UID.
  Future<ProfileModel> getProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      if (doc.exists) {
        // Use the fromMap factory to create a ProfileModel
        return ProfileModel.fromMap(doc.data()!);
      } else {
        // Handle case where user profile doesn't exist
        throw Exception('Perfil de usuário não encontrado.');
      }
    } catch (e) {
      // Handle potential errors, e.g., network issues
      debugPrint('Erro ao buscar perfil: $e');
      rethrow; // Re-throw the exception to be handled by the UI
    }
  }

  /// Updates a user's profile in Firestore.
  Future<void> updateProfile(ProfileModel profile) async {
    try {
      await _firestore.collection('users').doc(profile.uid).update(profile.toMap());
    } catch (e) {
      debugPrint('Erro ao atualizar perfil: $e');
      rethrow;
    }
  }
}
