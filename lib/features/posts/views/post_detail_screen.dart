import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:musiconnect/features/posts/models/post_model.dart';
import 'package:musiconnect/features/posts/services/post_service.dart';
import 'package:musiconnect/features/posts/widgets/comment_section.dart';
import 'package:musiconnect/features/auth/services/auth_service.dart'; // For current user ID
import 'package:musiconnect/features/auth/models/user_model.dart'; // For author details
import 'package:musiconnect/features/posts/widgets/video_player_widget.dart'; // Added
import 'package:musiconnect/features/posts/widgets/audio_player_widget.dart'; // Added
import 'package:musiconnect/widgets/report_content_dialog.dart'; // Added for reporting content

class PostDetailScreen extends StatefulWidget {
  final String postId;

  const PostDetailScreen({super.key, required this.postId});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final PostService _postService = PostService();
  final AuthService _authService = AuthService();
  PostModel? _post;
  UserModel? _author;
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    _fetchPostAndAuthor();
  }

  Future<void> _fetchPostAndAuthor() async {
    _post = await _postService.getPostById(widget.postId);
    if (_post != null) {
      _author = await _authService.getUserData(_post!.authorId);
      _isLiked = _post!.likes.contains(FirebaseAuth.instance.currentUser?.uid);
    }
    setState(() {});
  }

  Future<void> _toggleLike() async {
    if (FirebaseAuth.instance.currentUser == null) return;
    await _postService.toggleLike(widget.postId, FirebaseAuth.instance.currentUser!.uid);
    setState(() {
      _isLiked = !_isLiked;
      if (_isLiked) {
        _post!.likes.add(FirebaseAuth.instance.currentUser!.uid);
      } else {
        _post!.likes.remove(FirebaseAuth.instance.currentUser!.uid);
      }
    });
  }

  void _showReportDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return ReportContentDialog(
          contentId: widget.postId,
          contentType: 'post',
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_post == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Post')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Post'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'report') {
                _showReportDialog();
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'report',
                child: Text('Denunciar Post'),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundImage: _author?.profileImageUrl != null
                            ? NetworkImage(_author!.profileImageUrl!) as ImageProvider
                            : null,
                        child: _author?.profileImageUrl == null ? const Icon(Icons.person) : null,
                      ),
                      const SizedBox(width: 8.0),
                      Text(
                        _author?.name ?? 'Usuário Desconhecido',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10.0),
                  Text(_post!.content, style: const TextStyle(fontSize: 16)),
                  if (_post!.imageUrl != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10.0),
                      child: Image.network(_post!.imageUrl!),
                    ),
                  if (_post!.videoUrl != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10.0),
                      child: VideoPlayerWidget(videoUrl: _post!.videoUrl!),
                    ),
                  if (_post!.audioUrl != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10.0),
                      child: AudioPlayerWidget(audioUrl: _post!.audioUrl!),
                    ),
                  const SizedBox(height: 10.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(_isLiked ? Icons.favorite : Icons.favorite_border, color: _isLiked ? Colors.red : null),
                            onPressed: _toggleLike,
                          ),
                          Text('${_post!.likes.length}'),
                          const SizedBox(width: 16.0),
                          const Icon(Icons.comment),
                          Text('${_post!.commentCount}'),
                        ],
                      ),
                      const Icon(Icons.share),
                    ],
                  ),
                  Text(
                    '${_post!.timestamp.toDate().day}/${_post!.timestamp.toDate().month}/${_post!.timestamp.toDate().year} ${_post!.timestamp.toDate().hour}:${_post!.timestamp.toDate().minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Divider(),
            CommentSection(postId: widget.postId), // Comment section for this post
          ],
        ),
      ),
    );
  }
}