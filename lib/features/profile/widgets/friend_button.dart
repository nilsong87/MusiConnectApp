import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

enum FriendStatus { notFriends, requestSent, requestReceived, friends }

class FriendButton extends StatefulWidget {
  final String profileUserId;
  const FriendButton({super.key, required this.profileUserId});

  @override
  State<FriendButton> createState() => _FriendButtonState();
}

class _FriendButtonState extends State<FriendButton> {
  final currentUser = FirebaseAuth.instance.currentUser!;
  FriendStatus _friendStatus = FriendStatus.notFriends;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkFriendStatus();
  }

  Future<void> _checkFriendStatus() async {
    setState(() { _isLoading = true; });
    
    // 1. Check if they are already friends
    final userDoc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
    final List friends = userDoc.data()?['friends'] ?? [];
    if (friends.contains(widget.profileUserId)) {
      setState(() {
        _friendStatus = FriendStatus.friends;
        _isLoading = false;
      });
      return;
    }

    // 2. Check for outgoing request
    final outgoingRequest = await FirebaseFirestore.instance.collection('friend_requests')
        .where('fromId', isEqualTo: currentUser.uid)
        .where('toId', isEqualTo: widget.profileUserId)
        .get();
    if (outgoingRequest.docs.isNotEmpty) {
      setState(() {
        _friendStatus = FriendStatus.requestSent;
        _isLoading = false;
      });
      return;
    }

    // 3. Check for incoming request
    final incomingRequest = await FirebaseFirestore.instance.collection('friend_requests')
        .where('fromId', isEqualTo: widget.profileUserId)
        .where('toId', isEqualTo: currentUser.uid)
        .get();
    if (incomingRequest.docs.isNotEmpty) {
      setState(() {
        _friendStatus = FriendStatus.requestReceived;
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _friendStatus = FriendStatus.notFriends;
      _isLoading = false;
    });
  }

  void _sendFriendRequest() async {
    setState(() { _isLoading = true; });
    try {
      await FirebaseFirestore.instance.collection('friend_requests').add({
        'fromId': currentUser.uid,
        'toId': widget.profileUserId,
        'status': 'pending',
        'createdAt': Timestamp.now(),
      });
    } catch (e) {
      _showSnackBar('Failed to send friend request.');
    } finally {
      _checkFriendStatus();
    }
  }

  void _cancelRequest() async {
    setState(() { _isLoading = true; });
    try {
      final request = await FirebaseFirestore.instance.collection('friend_requests')
          .where('fromId', isEqualTo: currentUser.uid)
          .where('toId', isEqualTo: widget.profileUserId)
          .get();
      if (request.docs.isNotEmpty) {
        await request.docs.first.reference.delete();
      }
    } catch (e) {
      _showSnackBar('Failed to cancel request.');
    }
    finally {
      _checkFriendStatus();
    }
  }

  void _acceptRequest() async {
    setState(() { _isLoading = true; });
    try {
      WriteBatch batch = FirebaseFirestore.instance.batch();

      // Add to current user's friends list
      batch.update(FirebaseFirestore.instance.collection('users').doc(currentUser.uid), {
        'friends': FieldValue.arrayUnion([widget.profileUserId])
      });

      // Add to other user's friends list
      batch.update(FirebaseFirestore.instance.collection('users').doc(widget.profileUserId), {
        'friends': FieldValue.arrayUnion([currentUser.uid])
      });

      // Delete the friend request
      final request = await FirebaseFirestore.instance.collection('friend_requests')
          .where('fromId', isEqualTo: widget.profileUserId)
          .where('toId', isEqualTo: currentUser.uid)
          .get();
      if (request.docs.isNotEmpty) {
        batch.delete(request.docs.first.reference);
      }

      await batch.commit();
    } catch (e) {
      _showSnackBar('Failed to accept request.');
    } finally {
      _checkFriendStatus();
    }
  }

  void _declineRequest() async {
    setState(() { _isLoading = true; });
    try {
      final request = await FirebaseFirestore.instance.collection('friend_requests')
          .where('fromId', isEqualTo: widget.profileUserId)
          .where('toId', isEqualTo: currentUser.uid)
          .get();
      if (request.docs.isNotEmpty) {
        await request.docs.first.reference.delete();
      }
    } catch (e) {
      _showSnackBar('Failed to decline request.');
    } finally {
      _checkFriendStatus();
    }
  }

  void _unfriend() async {
    setState(() { _isLoading = true; });
    try {
      WriteBatch batch = FirebaseFirestore.instance.batch();

      // Remove from current user's friends list
      batch.update(FirebaseFirestore.instance.collection('users').doc(currentUser.uid), {
        'friends': FieldValue.arrayRemove([widget.profileUserId])
      });

      // Remove from other user's friends list
      batch.update(FirebaseFirestore.instance.collection('users').doc(widget.profileUserId), {
        'friends': FieldValue.arrayRemove([currentUser.uid])
      });

      await batch.commit();
    } catch (e) {
      _showSnackBar('Failed to unfriend.');
    } finally {
      _checkFriendStatus();
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Theme.of(context).colorScheme.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return ElevatedButton(onPressed: null, child: const Text('Loading...'));
    }

    switch (_friendStatus) {
      case FriendStatus.friends:
        return ElevatedButton(onPressed: _unfriend, child: const Text('Friends'));
      case FriendStatus.requestSent:
        return ElevatedButton(onPressed: _cancelRequest, child: const Text('Request Sent'));
      case FriendStatus.requestReceived:
        return Row(
          children: [
            Expanded(child: ElevatedButton(onPressed: _acceptRequest, child: const Text('Accept'))),
            const SizedBox(width: 8),
            Expanded(child: ElevatedButton(onPressed: _declineRequest, child: const Text('Decline'))),
          ],
        );
      case FriendStatus.notFriends:
        return ElevatedButton(onPressed: _sendFriendRequest, child: const Text('Add Friend'));
    }
  }
}
