import 'package:flutter/material.dart';
import 'package:musiconnect/features/auth/services/auth_service.dart';
import 'package:musiconnect/features/home/widgets/story_carousel.dart';
import 'package:musiconnect/features/home/widgets/live_section.dart';
import 'package:musiconnect/features/home/widgets/post_feed.dart';
import 'package:musiconnect/features/home/widgets/create_post_widget.dart';
import 'package:musiconnect/features/chat/views/chat_list_screen.dart'; // Import ChatListScreen

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MusiConnect'),
        actions: [
          IconButton(
            icon: const Icon(Icons.message),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ChatListScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _authService.signOut();
              // Navigate back to login or splash screen
              // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginScreen()));
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: const [
            CreatePostWidget(), // Widget para criar posts
            Divider(),
            StoryCarousel(), // Carrossel de Stories
            Divider(),
            LiveSection(), // Seção de Lives
            Divider(),
            PostFeed(), // Feed principal de posts
          ],
        ),
      ),
      // FloatingActionButton for quick actions, e.g., create post, start live
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Action for FAB, e.g., open a modal for post creation
          debugPrint('FAB pressed');
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
