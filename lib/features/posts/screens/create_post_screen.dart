import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:musiconnect/features/posts/models/post_model.dart';
import 'package:musiconnect/features/posts/repository/posts_repository.dart';
import 'package:musiconnect/repositories/storage_repository.dart';
import 'package:uuid/uuid.dart';

class CreatePostScreen extends StatefulWidget {
  final String? groupId;
  const CreatePostScreen({super.key, this.groupId});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _postTextController = TextEditingController();
  bool _isLoading = false;
  File? _selectedImage;
  File? _selectedVideo;
  File? _selectedAudio;

  @override
  void dispose() {
    _postTextController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _selectedVideo = null;
        _selectedAudio = null;
      });
    }
  }

  Future<void> _pickVideo() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.video);
    if (result != null) {
      setState(() {
        _selectedVideo = File(result.files.single.path!);
        _selectedImage = null;
        _selectedAudio = null;
      });
    }
  }

  Future<void> _pickAudio() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null) {
      setState(() {
        _selectedAudio = File(result.files.single.path!);
        _selectedImage = null;
        _selectedVideo = null;
      });
    }
  }

  Future<void> _createPost() async {
    if (_postTextController.text.trim().isEmpty && _selectedImage == null && _selectedVideo == null && _selectedAudio == null) {
      return; // Don't post empty content
    }

    setState(() {
      _isLoading = true;
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Você precisa estar logado para criar um post.')),
      );
      return;
    }

    try {
      String? imageUrl;
      String? videoUrl;
      String? audioUrl;

      if (_selectedImage != null) {
        imageUrl = await StorageRepository().uploadFile(folder: 'posts/images', file: _selectedImage!);
      } else if (_selectedVideo != null) {
        videoUrl = await StorageRepository().uploadFile(folder: 'posts/videos', file: _selectedVideo!);
      } else if (_selectedAudio != null) {
        audioUrl = await StorageRepository().uploadFile(folder: 'posts/audio', file: _selectedAudio!);
      }

      final newPost = PostModel(
        id: const Uuid().v4(),
        authorId: user.uid,
        content: _postTextController.text.trim(),
        timestamp: Timestamp.now(),
        likes: [],
        imageUrl: imageUrl,
        videoUrl: videoUrl,
        audioUrl: audioUrl,
        groupId: widget.groupId,
      );

      await PostsRepository().createPost(newPost);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Post criado com sucesso!')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao criar post: ${e.toString()}'),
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
        title: const Text('Criar Post'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : TextButton(
                    onPressed: _createPost,
                    child: const Text('POST'),
                  ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _postTextController,
              decoration: const InputDecoration(
                hintText: 'O que está pensando, músico?',
                border: InputBorder.none,
              ),
              maxLines: 10,
              autofocus: true,
            ),
            if (_selectedImage != null)
              Image.file(
                _selectedImage!,
                height: 200,
              ),
            if (_selectedVideo != null)
              const Icon(Icons.videocam, size: 100),
            if (_selectedAudio != null)
              const Icon(Icons.audiotrack, size: 100),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: const Icon(Icons.photo_camera),
                  onPressed: _pickImage,
                  tooltip: 'Adicionar Imagem',
                ),
                IconButton(
                  icon: const Icon(Icons.videocam),
                  onPressed: _pickVideo,
                  tooltip: 'Adicionar Vídeo',
                ),
                IconButton(
                  icon: const Icon(Icons.music_note),
                  onPressed: _pickAudio,
                  tooltip: 'Adicionar Áudio',
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
