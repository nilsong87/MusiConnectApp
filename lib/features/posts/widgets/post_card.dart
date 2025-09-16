import 'package:flutter/material.dart';
import 'package:musiconnect/features/posts/models/post_model.dart';

class PostCard extends StatelessWidget {
  final PostModel post;

  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(post.content),
            if (post.imageUrl != null)
              Image.network(post.imageUrl!),
            if (post.videoUrl != null)
              // A simple placeholder for video
              Container(
                height: 200,
                color: Colors.black,
                child: const Center(
                  child: Icon(Icons.play_circle_fill, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }
}