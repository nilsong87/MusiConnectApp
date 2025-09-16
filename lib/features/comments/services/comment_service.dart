import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:musiconnect/features/comments/models/comment_model.dart';
import 'package:musiconnect/features/posts/services/post_service.dart'; // To update post comment count

class CommentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final PostService _postService = PostService();

  User? get currentUser => _auth.currentUser;

  // Add a new comment to a post
  Future<void> addComment({
    required String postId,
    required String authorId,
    required String content,
  }) async {
    if (currentUser == null) return;

    final String commentId = _firestore.collection('posts').doc(postId).collection('comments').doc().id;
    final CommentModel newComment = CommentModel(
      id: commentId,
      postId: postId,
      authorId: authorId,
      content: content,
      timestamp: DateTime.now(),
    );

    await _firestore
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .doc(commentId)
        .set(newComment.toFirestore());

    // Increment comment count on the post
    await _postService.incrementCommentCount(postId, 1);
  }

  // Get a stream of comments for a specific post
  Stream<List<CommentModel>> getCommentsForPost(String postId) {
    return _firestore
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => CommentModel.fromFirestore(doc)).toList();
    });
  }

  // Delete a comment
  Future<void> deleteComment(String postId, String commentId) async {
    await _firestore
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .doc(commentId)
        .delete();

    // Decrement comment count on the post
    await _postService.incrementCommentCount(postId, -1);
  }
}
