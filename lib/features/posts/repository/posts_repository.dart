
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:musiconnect/features/posts/models/post_model.dart';
import 'package:flutter/foundation.dart';

class PostsRepository {
  final FirebaseFirestore _firestore;

  PostsRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _posts => _firestore.collection('posts');

  Future<void> createPost(PostModel post) async {
    try {
      await _posts.doc(post.id).set(post.toFirestore());
    } catch (e) {
      debugPrint('Erro ao criar post: $e');
      rethrow;
    }
  }

  Stream<List<PostModel>> getPosts() {
    return _posts.orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return PostModel.fromFirestore(doc);
      }).toList();
    });
  }

  Stream<List<PostModel>> getPostsForGroup(String groupId) {
    return _posts
        .where('groupId', isEqualTo: groupId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return PostModel.fromFirestore(doc);
      }).toList();
    });
  }

  Stream<List<PostModel>> getPostsByUser(String userId) {
    return _posts
        .where('authorId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return PostModel.fromFirestore(doc);
      }).toList();
    });
  }

  Future<void> updatePost(PostModel post) async {
    try {
      await _posts.doc(post.id).update(post.toFirestore());
    } catch (e) {
      debugPrint('Erro ao atualizar post: $e');
      rethrow;
    }
  }

  Future<void> deletePost(String postId) async {
    try {
      await _posts.doc(postId).delete();
    } catch (e) {
      debugPrint('Erro ao deletar post: $e');
      rethrow;
    }
  }

  Future<void> reportPost(String postId, String reporterId) async {
    try {
      await _firestore.collection('reports').add({
        'postId': postId,
        'reporterId': reporterId,
        'createdAt': Timestamp.now(),
      });
    } catch (e) {
      debugPrint('Erro ao denunciar post: $e');
      rethrow;
    }
  }
}
