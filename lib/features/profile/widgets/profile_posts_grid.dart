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
        Widget mediaPreviewWidget;

        if (post.imageUrl != null) {
          mediaPreviewWidget = Image.network(post.imageUrl!, fit: BoxFit.cover);
        } else if (post.videoUrl != null) {
          // For grid, just show a video icon, actual player in detail screen
          mediaPreviewWidget = Stack(
            alignment: Alignment.center,
            children: [
              // You might want a thumbnail here if available
              Container(color: Colors.black),
              const Icon(Icons.play_circle_fill, size: 40, color: Colors.white),
            ],
          );
        } else if (post.audioUrl != null) {
          // For grid, just show an audio icon, actual player in detail screen
          mediaPreviewWidget = Stack(
            alignment: Alignment.center,
            children: [
              Container(color: Colors.blueGrey),
              const Icon(Icons.music_note, size: 40, color: Colors.white),
            ],
          );
        } else {
          mediaPreviewWidget = const Center(child: Icon(Icons.broken_image, size: 40, color: Colors.white));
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
            child: mediaPreviewWidget,
          ),
        );
      },
    );
  }
}
