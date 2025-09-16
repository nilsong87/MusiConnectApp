import 'package:flutter/material.dart';
import 'package:musiconnect/features/posts/models/post_model.dart';
import 'package:musiconnect/features/posts/views/post_detail_screen.dart';

class ProfilePostsGrid extends StatelessWidget {
  final List<PostModel> posts;

  const ProfilePostsGrid({super.key, required this.posts});

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) {
      return const Center(child: Text('Nenhuma publicação para exibir.'));
    }

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        Widget imageWidget;

        if (post.imageUrl != null) {
          imageWidget = Image.network(post.imageUrl!, fit: BoxFit.cover);
        } else if (post.videoUrl != null) {
          imageWidget = const Center(child: Icon(Icons.videocam, size: 40, color: Colors.white));
        } else if (post.audioUrl != null) {
          imageWidget = const Center(child: Icon(Icons.audiotrack, size: 40, color: Colors.white));
        } else {
          imageWidget = const Center(child: Icon(Icons.broken_image, size: 40, color: Colors.white));
        }

        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => PostDetailScreen(postId: post.id),
              ),
            );
          },
          child: Container(
            color: Colors.grey[800], // Background color for video/audio placeholders
            child: imageWidget,
          ),
        );
      },
    );
  }
}
