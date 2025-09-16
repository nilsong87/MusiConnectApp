
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:musiconnect/features/posts/models/post_model.dart';
import 'package:musiconnect/features/posts/repository/posts_repository.dart';
import 'package:musiconnect/features/profile/models/profile_model.dart';
import 'package:musiconnect/features/profile/screens/edit_profile_screen.dart';
import 'package:musiconnect/features/profile/widgets/profile_posts_grid.dart';

class ProfileScreen extends StatefulWidget {
  final ProfileModel profile;

  const ProfileScreen({super.key, required this.profile});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late ProfileModel _currentProfile;
  late Stream<List<PostModel>> _userPostsStream;

  @override
  void initState() {
    super.initState();
    _currentProfile = widget.profile;
    _userPostsStream = PostsRepository().getPostsByUser(_currentProfile.uid);
  }

  void _navigateToEditScreen() async {
    final result = await Navigator.of(context).push<ProfileModel>(
      MaterialPageRoute(
        builder: (ctx) => EditProfileScreen(profile: _currentProfile),
      ),
    );

    if (result != null) {
      setState(() {
        _currentProfile = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final currentUser = FirebaseAuth.instance.currentUser;
    final isCurrentUserProfile = currentUser != null && currentUser.uid == _currentProfile.uid;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('@${_currentProfile.alias}'),
          backgroundColor: colors.surface,
          elevation: 0,
          actions: [
            if (isCurrentUserProfile)
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: _navigateToEditScreen,
              ),
          ],
        ),
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: _currentProfile.photoUrl != null
                            ? NetworkImage(_currentProfile.photoUrl!)
                            : null,
                        backgroundColor: Colors.grey,
                        child: _currentProfile.photoUrl == null
                            ? const Icon(Icons.person, size: 50, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _currentProfile.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _currentProfile.status,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatColumn('Amigos', _currentProfile.friendCount.toString()),
                          _buildStatColumn('Posts', _currentProfile.postCount.toString()),
                          _buildStatColumn('Visto', _currentProfile.profileViewCount.toString()),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverPersistentHeader(
                delegate: _SliverAppBarDelegate(
                  TabBar(
                    labelColor: colors.primary,
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: colors.primary,
                    tabs: const [
                      Tab(icon: Icon(Icons.videocam), text: 'Vídeos'),
                      Tab(icon: Icon(Icons.photo), text: 'Fotos'),
                      Tab(icon: Icon(Icons.music_note), text: 'Músicas'),
                    ],
                  ),
                ),
                pinned: true,
              ),
            ];
          },
          body: StreamBuilder<List<PostModel>>(
            stream: _userPostsStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const Center(child: Text('Erro ao carregar posts.'));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('Nenhum post para exibir.'));
              }

              final allPosts = snapshot.data!;
              final videoPosts = allPosts.where((post) => post.videoUrl != null).toList();
              final imagePosts = allPosts.where((post) => post.imageUrl != null).toList();
              final audioPosts = allPosts.where((post) => post.audioUrl != null).toList();

              return TabBarView(
                children: [
                  ProfilePostsGrid(posts: videoPosts),
                  ProfilePostsGrid(posts: imagePosts),
                  ProfilePostsGrid(posts: audioPosts),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Column _buildStatColumn(String title, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
