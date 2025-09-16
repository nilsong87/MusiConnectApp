import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:musiconnect/features/posts/screens/create_post_screen.dart';
import 'package:musiconnect/features/posts/widgets/post_card.dart';
import 'package:musiconnect/features/profile/models/profile_model.dart';
import 'package:musiconnect/features/stories/models/story.dart';
import 'package:musiconnect/features/stories/screens/create_story_screen.dart';
import 'package:musiconnect/features/stories/widgets/story_viewer.dart';
import 'package:musiconnect/features/groups/screens/groups_screen.dart';
import 'package:musiconnect/features/lives/screens/lives_screen.dart';
import 'package:musiconnect/features/profile/screens/profile_screen.dart';
import 'package:musiconnect/features/profile/repository/profile_repository.dart';
import 'package:musiconnect/features/jobs/screens/jobs_screen.dart';
import 'package:musiconnect/features/posts/models/post_model.dart';
import 'package:musiconnect/features/posts/repository/posts_repository.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<String> _friendsIds = [];
  final _currentUser = FirebaseAuth.instance.currentUser;
  final PostsRepository _postsRepository = PostsRepository();

  @override
  void initState() {
    super.initState();
    _fetchFriends();
  }

  Future<void> _fetchFriends() async {
    if (_currentUser == null) return;

    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(_currentUser.uid)
        .get();
    if (userDoc.exists) {
      if (!mounted) return; // Added mounted check
      setState(() {
        _friendsIds = List<String>.from(userDoc.data()?['friends'] ?? []);
      });
    }
  }

  Widget _buildUserProfileTitle() {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      return const Text('MusiConnect');
    }

    return StreamBuilder<ProfileModel>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .snapshots()
          .map((snapshot) => ProfileModel.fromMap(snapshot.data()!)),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircleAvatar(
            radius: 20,
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return const Text('MusiConnect');
        }

        final userProfile = snapshot.data!;
        return CircleAvatar(
          radius: 20,
          backgroundImage: (userProfile.photoUrl != null &&
                  userProfile.photoUrl!.isNotEmpty)
              ? NetworkImage(userProfile.photoUrl!)
              : null,
          child: (userProfile.photoUrl == null ||
                  userProfile.photoUrl!.isEmpty)
              ? const Icon(Icons.person, size: 20)
              : null,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _buildUserProfileTitle(),
        actions: [
          IconButton(
            icon: const Icon(Icons.groups), // Icon for groups
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => const GroupsScreen()));
            },
            tooltip: 'Grupos',
          ),
          IconButton(
            icon: const Icon(Icons.work_outline),
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => const JobsScreen()));
            },
            tooltip: 'Vagas',
          ),
          IconButton(
            icon: const Icon(Icons.person), // Icon for profile
            onPressed: () async {
              if (_currentUser == null) return;

              // Mostrar um indicador de carregamento
              if (!mounted) return; // Added mounted check
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Carregando perfil...')));

              try {
                final profile = await ProfileRepository().getProfile(_currentUser.uid);
                if (mounted) {
                  Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => ProfileScreen(profile: profile)));
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao carregar perfil: ${e.toString()}')));
                }
              }
            },
            tooltip: 'Perfil',
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Placeholder for Stories UI
          // Stories Section
          SliverToBoxAdapter(
            child: SizedBox(
              height: 120, // Height for story circles
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('stories').orderBy('createdAt', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  
                  final stories = snapshot.hasData ? snapshot.data!.docs
                      .map((doc) => Story.fromDocument(doc))
                      .where((story) => !story.viewers.contains(_currentUser?.uid))
                      .toList() : [];

                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: stories.length + 1, // +1 for the create story button
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _buildCreateStoryButton(context);
                      }
                      final story = stories[index - 1];
                      return GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (ctx) => StoryViewer(story: story),
                          ));
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: Colors.grey[300],
                                child: const Icon(Icons.person, size: 30), // Placeholder for user's profile pic
                              ),
                              const SizedBox(height: 4),
                              Text(story.userId.isNotEmpty ? story.userId.substring(0, 5) : 'User'), // Display username or 'User'
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
          const SliverToBoxAdapter(child: Divider()),

          const SliverToBoxAdapter(child: Divider()),

          // LIVES UI
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => const LivesScreen()));
                },
                child: const Text('Go to LIVES'),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: Divider()),

          // Posts Feed title
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('Posts Feed', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),

          // Stream of Posts
          StreamBuilder<List<PostModel>>(
            stream: _postsRepository.getPosts(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return const SliverToBoxAdapter(
                  child: Center(child: Text('Something went wrong')),
                );
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text('No posts yet. Be the first to share!'),
                    ),
                  ),
                );
              }

              final allPosts = snapshot.data!;
              final List<PostModel> friendPosts = [];
              final List<PostModel> otherPosts = [];

              for (var post in allPosts) {
                if (_friendsIds.contains(post.authorId)) { 
                  friendPosts.add(post);
                } else {
                  otherPosts.add(post);
                }
              }

              // Combine and prioritize friend posts
              final prioritizedPosts = [...friendPosts, ...otherPosts];


              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return PostCard(post: prioritizedPosts[index]);
                  },
                  childCount: prioritizedPosts.length,
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => const CreatePostScreen()));
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCreateStoryButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => const CreateStoryScreen()));
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Icon(Icons.add, color: Colors.white),
            ),
            const SizedBox(height: 4),
            const Text('Create'),
          ],
        ),
      ),
    );
  }
}