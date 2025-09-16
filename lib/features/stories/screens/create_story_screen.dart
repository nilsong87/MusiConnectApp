import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

class CreateStoryScreen extends StatefulWidget {
  const CreateStoryScreen({super.key});

  @override
  State<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends State<CreateStoryScreen> {
  bool _isLoading = false;
  XFile? _videoFile;
  VideoPlayerController? _videoController;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _pickVideo() async {
    final pickedFile = await _picker.pickVideo(source: ImageSource.gallery, maxDuration: const Duration(seconds: 25));
    if (pickedFile != null) {
      setState(() {
        _videoFile = pickedFile;
        _videoController = VideoPlayerController.file(File(_videoFile!.path))
          ..initialize().then((_) {
            setState(() {});
            _videoController!.play();
          });
      });
    }
  }

  Future<String?> _uploadVideo(String storyId) async {
    if (_videoFile == null) return null;

    try {
      final ref = FirebaseStorage.instance.ref().child('story_videos').child('$storyId.mp4');
      await ref.putFile(File(_videoFile!.path));
      return await ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  Future<void> _createStory() async {
    if (_videoFile == null) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      final storiesCollection = FirebaseFirestore.instance.collection('stories');
      final newStoryRef = storiesCollection.doc();
      final videoUrl = await _uploadVideo(newStoryRef.id);

      if (videoUrl != null) {
        await newStoryRef.set({
          'videoUrl': videoUrl,
          'userId': user.uid,
          'createdAt': Timestamp.now(),
          'viewers': [],
        });
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to create story. Please try again.'),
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
        title: const Text('Create Story'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : TextButton(
                    onPressed: _createStory,
                    child: const Text('POST'),
                  ),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_videoController != null && _videoController!.value.isInitialized)
              AspectRatio(
                aspectRatio: _videoController!.value.aspectRatio,
                child: VideoPlayer(_videoController!),
              )
            else
              const Text('No video selected.'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _pickVideo,
              child: const Text('Pick Video'),
            ),
          ],
        ),
      ),
    );
  }
}
