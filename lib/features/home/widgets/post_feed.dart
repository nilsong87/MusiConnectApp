import 'package:flutter/material.dart';

class PostFeed extends StatelessWidget {
  const PostFeed({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(), // To allow SingleChildScrollView to work
      shrinkWrap: true,
      itemCount: 5, // Placeholder for number of posts
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(child: Text('U')),
                    const SizedBox(width: 8.0),
                    Text('Usuário ${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 10.0),
                Text('Este é o conteúdo da postagem ${index + 1}. Lorem ipsum dolor sit amet, consectetur adipiscing elit.'),
                const SizedBox(height: 10.0),
                // Placeholder for post image/video
                Container(
                  height: 200,
                  color: Colors.grey[300],
                  child: const Center(child: Text('Conteúdo da Postagem')),
                ),
                const SizedBox(height: 10.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.favorite_border), Text(' 12'),
                        SizedBox(width: 16.0),
                        Icon(Icons.comment), Text(' 5'),
                      ],
                    ),
                    const Icon(Icons.share),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
