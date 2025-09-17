import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:musiconnect/features/auth/services/auth_service.dart';
import 'package:musiconnect/features/auth/models/user_model.dart';
import 'package:musiconnect/features/posts/models/post_model.dart';
import 'package:musiconnect/features/posts/services/post_service.dart';
import 'package:musiconnect/features/posts/widgets/post_card.dart';
import 'package:musiconnect/features/profile/views/edit_profile_screen.dart';
import 'package:musiconnect/features/profile/widgets/profile_header.dart';
import 'package:musiconnect/features/profile/widgets/profile_content_tabs.dart';
import 'package:musiconnect/widgets/report_content_dialog.dart'; // Added for reporting content

class ProfileScreen extends StatefulWidget {
  final String? userId; // Optional: if null, show current user's profile

  const ProfileScreen({super.key, this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  final PostService _postService = PostService(); // Add this
  UserModel? _userProfile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  Future<void> _fetchUserProfile() async {
    setState(() {
      _isLoading = true;
    });
    String? targetUserId = widget.userId ?? FirebaseAuth.instance.currentUser?.uid;

    if (targetUserId != null) {
      _userProfile = await _authService.getUserData(targetUserId);
    }

    setState(() {
      _isLoading = false;
    });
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
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Perfil')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_userProfile == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Perfil')),
        body: const Center(child: Text('Perfil não encontrado.')),
      );
    }

    bool isCurrentUser = _userProfile!.uid == FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text(_userProfile!.name),
        actions: [
          if (isCurrentUser)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditProfileScreen(user: _userProfile!),
                  ),
                );
                _fetchUserProfile(); // Refresh profile after editing
              },
            ),
          if (!isCurrentUser)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'report') {
                  _showReportDialog(_userProfile!.uid, 'profile');
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'report',
                  child: Text('Denunciar Usuário'),
                ),
              ],
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchUserProfile,
        child: SingleChildScrollView(
          child: Column(
            children: [
              ProfileHeader(user: _userProfile!), // User photo, name, stats
              const Divider(),
              ProfileContentTabs(userId: _userProfile!.uid), // Tabs for posts, media, etc.
              StreamBuilder<List<PostModel>>(
                stream: _postService.getPostsStreamForUser(_userProfile!.uid),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('Something went wrong'));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.data == null || snapshot.data!.isEmpty) {
                    return const Center(child: Text('No posts yet.'));
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      return PostCard(post: snapshot.data![index]);
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
