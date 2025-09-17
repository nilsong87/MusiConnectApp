import 'package:flutter/material.dart';
import 'package:musiconnect/features/comments/services/comment_service.dart'; // Will create this next
import 'package:musiconnect/features/comments/models/comment_model.dart'; // Will create this next
import 'package:musiconnect/features/auth/services/auth_service.dart';
import 'package:musiconnect/features/auth/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import for FirebaseAuth.instance.currentUser
import 'package:musiconnect/widgets/report_content_dialog.dart'; // Added for reporting content

class CommentSection extends StatefulWidget {
  final String postId;

  const CommentSection({super.key, required this.postId});

  @override
  State<CommentSection> createState() => _CommentSectionState();
}

class _CommentSectionState extends State<CommentSection> {
  final CommentService _commentService = CommentService();
  final AuthService _authService = AuthService();
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _addComment() async {
    if (_commentController.text.isEmpty || FirebaseAuth.instance.currentUser == null) return;

    await _commentService.addComment(
      postId: widget.postId,
      authorId: FirebaseAuth.instance.currentUser!.uid,
      content: _commentController.text,
    );
    _commentController.clear();
  }

  void _showReportDialog(String contentId, String contentType) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return ReportContentDialog(
          contentId: contentId,
          contentType: contentType,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            'Comentários',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commentController,
                  decoration: const InputDecoration(
                    hintText: 'Adicionar um comentário...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: _addComment,
              ),
            ],
          ),
        ),
        StreamBuilder<List<CommentModel>>(
          stream: _commentService.getCommentsForPost(widget.postId),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Erro: ${snapshot.error}'));
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(8.0),
                child: Center(child: Text('Nenhum comentário ainda.')),
              );
            }

            final comments = snapshot.data!;
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: comments.length,
              itemBuilder: (context, index) {
                final comment = comments[index];
                return FutureBuilder<UserModel?>(
                  future: _authService.getUserData(comment.authorId),
                  builder: (context, authorSnapshot) {
                    UserModel? author = authorSnapshot.data;
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: author?.profileImageUrl != null
                            ? NetworkImage(author!.profileImageUrl!) as ImageProvider
                            : null,
                        child: author?.profileImageUrl == null ? const Icon(Icons.person) : null,
                      ),
                      title: Text(author?.name ?? 'Usuário Desconhecido'),
                      subtitle: Text(comment.content),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${comment.timestamp.hour}:${comment.timestamp.minute.toString().padLeft(2, '0')}',
                            style: const TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'report') {
                                _showReportDialog(comment.id, 'comment');
                              }
                            },
                            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                              const PopupMenuItem<String>(
                                value: 'report',
                                child: Text('Denunciar Comentário'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ],
    );
  }
}
