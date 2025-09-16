import 'package:flutter/material.dart';
import 'package:musiconnect/features/posts/models/post_model.dart';
import 'package:musiconnect/features/posts/repository/posts_repository.dart';

class EditPostScreen extends StatefulWidget {
  final PostModel post;

  const EditPostScreen({super.key, required this.post});

  @override
  State<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends State<EditPostScreen> {
  final _postTextController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _postTextController.text = widget.post.content;
  }

  @override
  void dispose() {
    _postTextController.dispose();
    super.dispose();
  }

  Future<void> _updatePost() async {
    if (_postTextController.text.trim().isEmpty) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final updatedPost = widget.post.copyWith(content: _postTextController.text.trim());
      await PostsRepository().updatePost(updatedPost);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Post atualizado com sucesso!')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao atualizar post: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Post'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : TextButton(
                    onPressed: _updatePost,
                    child: const Text('SALVAR'),
                  ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: TextField(
          controller: _postTextController,
          decoration: const InputDecoration(
            hintText: 'O que está pensando, músico?',
            border: InputBorder.none,
          ),
          maxLines: 10,
          autofocus: true,
        ),
      ),
    );
  }
}
