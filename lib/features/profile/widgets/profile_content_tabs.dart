import 'package:flutter/material.dart';
import 'package:musiconnect/features/posts/models/post_model.dart';
import 'package:musiconnect/features/posts/services/post_service.dart';
import 'package:musiconnect/features/posts/views/post_detail_screen.dart'; // Import PostDetailScreen

class ProfileContentTabs extends StatefulWidget {
  final String userId;

  const ProfileContentTabs({super.key, required this.userId});

  @override
  State<ProfileContentTabs> createState() => _ProfileContentTabsState();
}

class _ProfileContentTabsState extends State<ProfileContentTabs> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final PostService _postService = PostService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.photo), text: 'Fotos'),
            Tab(icon: Icon(Icons.videocam), text: 'Vídeos'),
            Tab(icon: Icon(Icons.music_note), text: 'Músicas'),
          ],
        ),
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.6, // Adjust height as needed
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildMediaGrid('image'),
              _buildMediaGrid('video'),
              _buildMediaGrid('audio'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMediaGrid(String mediaType) {
    return StreamBuilder<List<PostModel>>(
      stream: _postService.getPostsStreamFiltered(widget.userId, mediaType), // Use new method
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Erro: ${snapshot.error}'));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text('Nenhum(a) $mediaType encontrado(a).'));
        }

        final filteredPosts = snapshot.data!
            .where((post) {
              if (mediaType == 'image') return post.imageUrl != null;
              if (mediaType == 'video') return post.videoUrl != null;
              if (mediaType == 'audio') return post.audioUrl != null;
              return false;
            })
            .toList();

        if (filteredPosts.isEmpty) {
          return Center(child: Text('Nenhum(a) $mediaType encontrado(a).'));
        }

        return GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
          ),
          itemCount: filteredPosts.length,
          itemBuilder: (context, index) {
            final post = filteredPosts[index];
            Widget mediaWidget;

            if (mediaType == 'image' && post.imageUrl != null) {
              mediaWidget = Image.network(post.imageUrl!, fit: BoxFit.cover);
            } else if (mediaType == 'video' && post.videoUrl != null) {
              mediaWidget = const Center(child: Icon(Icons.videocam, size: 40, color: Colors.white));
            } else if (mediaType == 'audio' && post.audioUrl != null) {
              mediaWidget = const Center(child: Icon(Icons.music_note, size: 40, color: Colors.white));
            } else {
              mediaWidget = const Center(child: Icon(Icons.broken_image, size: 40, color: Colors.white));
            }

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PostDetailScreen(postId: post.id),
                  ),
                );
              },
              child: Container(
                color: Colors.grey[800], // Background color for video/audio placeholders
                child: mediaWidget,
              ),
            );
          },
        );
      },
    );
  }
}
