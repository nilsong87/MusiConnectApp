import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:musiconnect/features/posts/models/post_model.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Added
import 'dart:io'; // Added
import 'package:uuid/uuid.dart'; // Added
import 'package:musiconnect/repositories/storage_repository.dart'; // Added

class PostService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<List<PostModel>> getPostsStreamForUser(String userId) {
    return _firestore
        .collection('posts')
        .where('authorId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => PostModel.fromFirestore(doc)).toList();
    });
  }

  Future<void> incrementCommentCount(String postId, int count) async {
    await _firestore.collection('posts').doc(postId).update({
      'commentCount': FieldValue.increment(count),
    });
  }

  Future<PostModel?> getPostById(String postId) async {
    final doc = await _firestore.collection('posts').doc(postId).get();
    if (doc.exists) {
      return PostModel.fromFirestore(doc);
    }
    return null;
  }

  Future<void> toggleLike(String postId, String userId) async {
    final postRef = _firestore.collection('posts').doc(postId);
    await _firestore.runTransaction((transaction) async {
      final postSnapshot = await transaction.get(postRef);
      if (postSnapshot.exists) {
        final post = PostModel.fromFirestore(postSnapshot);
        List<String> currentLikes = List<String>.from(post.likes);

        if (currentLikes.contains(userId)) {
          currentLikes.remove(userId);
        } else {
          currentLikes.add(userId);
        }
        transaction.update(postRef, {'likes': currentLikes});
      }
    });
  }

  Stream<List<PostModel>> getPostsStreamFiltered(String userId, String mediaType) {
    Query query = _firestore.collection('posts').where('authorId', isEqualTo: userId);

    if (mediaType == 'image') {
      query = query.where('imageUrl', isNotEqualTo: null);
    } else if (mediaType == 'video') {
      query = query.where('videoUrl', isNotEqualTo: null);
    } else if (mediaType == 'audio') {
      query = query.where('audioUrl', isNotEqualTo: null);
    }

    return query.orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => PostModel.fromFirestore(doc)).toList();
    });
  }

  Future<void> createPost({
    required String content,
    List<File>? mediaFiles,
    required String mediaType,
    String? groupId,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not logged in');
    }

    String? imageUrl;
    String? videoUrl;
    String? audioUrl;

    if (mediaFiles != null && mediaFiles.isNotEmpty) {
      final file = mediaFiles.first;
      if (mediaType == 'image') {
        imageUrl = await StorageRepository().uploadFile(folder: 'posts/images', file: file);
      } else if (mediaType == 'video') {
        videoUrl = await StorageRepository().uploadFile(folder: 'posts/videos', file: file);
      } else if (mediaType == 'audio') {
        audioUrl = await StorageRepository().uploadFile(folder: 'posts/audio', file: file);
      }
    }

    final newPost = PostModel(
      id: const Uuid().v4(),
      authorId: user.uid,
      content: content,
      timestamp: Timestamp.now(),
      likes: [],
      imageUrl: imageUrl,
      videoUrl: videoUrl,
      audioUrl: audioUrl,
      groupId: groupId,
    );

    await _firestore.collection('posts').doc(newPost.id).set(newPost.toFirestore());
  }
}
