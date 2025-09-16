import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CreateGroupPostScreen extends StatefulWidget {
  final String groupId;
  const CreateGroupPostScreen({super.key, required this.groupId});

  @override
  State<CreateGroupPostScreen> createState() => _CreateGroupPostScreenState();
}

class _CreateGroupPostScreenState extends State<CreateGroupPostScreen> {
  final _postTextController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _postTextController.dispose();
    super.dispose();
  }

  Future<void> _createPost() async {
    if (_postTextController.text.trim().isEmpty) return;

    setState(() { _isLoading = true; });

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      // Create the new post in the group's subcollection
      await FirebaseFirestore.instance
          .collection('groups')
          .doc(widget.groupId)
          .collection('posts')
          .add({
        'textContent': _postTextController.text.trim(),
        'authorId': user.uid,
        'createdAt': Timestamp.now(),
        'likes': [],
        'commentCount': 0,
      });

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to create post in group.'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Group Post'),
        actions: [
          _isLoading
              ? const Padding(padding: EdgeInsets.all(16.0), child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator()))
              : TextButton(onPressed: _createPost, child: const Text('POST')),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: TextField(
          controller: _postTextController,
          decoration: const InputDecoration(
            hintText: 'Share something with the trupe...',
            border: InputBorder.none,
          ),
          maxLines: 10,
          autofocus: true,
        ),
      ),
    );
  }
}
