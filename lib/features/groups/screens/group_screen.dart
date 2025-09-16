import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:musiconnect/features/groups/models/group_model.dart';
import 'package:musiconnect/features/groups/repository/group_repository.dart';
import 'package:musiconnect/features/posts/models/post_model.dart';
import 'package:musiconnect/features/posts/repository/posts_repository.dart';
import 'package:musiconnect/features/posts/screens/create_post_screen.dart';
import 'package:musiconnect/features/posts/widgets/post_card.dart';

class GroupScreen extends StatefulWidget {
  final String groupId;
  const GroupScreen({super.key, required this.groupId});

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {
  final GroupRepository _groupRepository = GroupRepository();
  final PostsRepository _postsRepository = PostsRepository();
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  final TextEditingController _postTextController = TextEditingController();
  bool _isLoadingAction = false; // New state variable for loading indicator

  @override
  void dispose() {
    _postTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes da Trupe'),
      ),
      body: StreamBuilder<GroupModel>(
        stream: _groupRepository.getGroupDetails(widget.groupId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('Trupe não encontrada.'));
          }

          var group = snapshot.data!;
          final bool isMember = group.members.contains(_currentUser?.uid);

          return Column(
            children: [
              // Group Header (Details)
              SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Foto da Trupe
                    if (group.groupPhotoUrl != null && group.groupPhotoUrl!.isNotEmpty)
                      Center(
                        child: CircleAvatar(
                          radius: 60,
                          backgroundImage: NetworkImage(group.groupPhotoUrl!),
                        ),
                      )
                    else
                      const Center(
                        child: CircleAvatar(
                          radius: 60,
                          child: Icon(Icons.groups, size: 60),
                        ),
                      ),
                    const SizedBox(height: 16),
                    // Nome da Trupe
                    Center(
                      child: Text(
                        group.name,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Descrição da Trupe
                    Text(
                      group.description,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    // Membros
                    Text(
                      'Membros: ${group.members.length}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    // Botão Entrar/Sair
                    Center(
                      child: ElevatedButton(
                        onPressed: _isLoadingAction ? null : () async {
                          if (_currentUser == null) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Você precisa estar logado para interagir com a trupe.')),
                            );
                            return;
                          }

                          setState(() {
                            _isLoadingAction = true; // Show loading indicator
                          });

                          try {
                            if (isMember) {
                              await _groupRepository.leaveGroup(group.id, _currentUser.uid);
                              if (!mounted) return;
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Você saiu da trupe ${group.name}.')),
                                );
                              }
                            } else {
                              await _groupRepository.joinGroup(group.id, _currentUser.uid);
                              if (!mounted) return;
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Você entrou na trupe ${group.name}!')),
                                );
                              }
                            }
                          } catch (e) {
                            if (!mounted) return;
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Erro ao interagir com a trupe: ${e.toString()}')),
                              );
                            }
                          } finally {
                            if (mounted) {
                              setState(() {
                                _isLoadingAction = false; // Hide loading indicator
                              });
                            }
                          }
                        },
                        child: _isLoadingAction
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : Text(isMember ? 'Sair da Trupe' : 'Entrar na Trupe'),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text('Posts da Trupe', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              // Group Posts Feed
              Expanded(
                child: StreamBuilder<List<PostModel>>(
                  stream: _postsRepository.getPostsForGroup(group.id),
                  builder: (context, postSnapshot) {
                    if (postSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (postSnapshot.hasError) {
                      return Center(child: Text('Erro ao carregar posts: ${postSnapshot.error}'));
                    }
                    if (!postSnapshot.hasData || postSnapshot.data!.isEmpty) {
                      return const Center(child: Text('Nenhum post ainda nesta trupe.'));
                    }

                    final groupPosts = postSnapshot.data!;
                    return ListView.builder(
                      itemCount: groupPosts.length,
                      itemBuilder: (context, index) {
                        return PostCard(post: groupPosts[index]);
                      },
                    );
                  },
                ),
              ),
              // Post Input Field
              if (isMember) // Apenas membros podem postar
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _postTextController,
                          decoration: const InputDecoration(
                            hintText: 'Escreva um post para a trupe...',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: null,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: () {
                          if (_postTextController.text.trim().isNotEmpty) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (ctx) => CreatePostScreen(
                                  groupId: group.id,
                                ),
                              ),
                            ).then((_) => _postTextController.clear()); // Limpa o campo após criar o post
                          }
                        },
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}