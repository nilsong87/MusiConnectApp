import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:musiconnect/features/auth/auth_gate.dart';
import 'package:musiconnect/features/profile/screens/edit_profile_screen.dart';
import 'package:musiconnect/features/profile/models/profile_model.dart';


class UserProfileScreen extends StatefulWidget {
  final String? userId;
  const UserProfileScreen({super.key, this.userId});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  late String _userIdToDisplay;
  final User? currentUser = FirebaseAuth.instance.currentUser;
  bool _isFriend = false;

  @override
  void initState() {
    super.initState();
    if (widget.userId != null) {
      _userIdToDisplay = widget.userId!;
    } else if (currentUser != null) {
      _userIdToDisplay = currentUser!.uid;
    } else {
      // This case should ideally not be reached if AuthGate is working correctly
      _userIdToDisplay = '';
    }

    if (_userIdToDisplay.isNotEmpty) {
      _checkIfFriend();
    }
  }

  Future<void> _checkIfFriend() async {
    if (currentUser == null) return;
    final userDoc = await FirebaseFirestore.instance.collection('users').doc(currentUser!.uid).get();
    if (userDoc.exists) {
      final friends = List<String>.from(userDoc.data()?['friends'] ?? []);
      setState(() {
        _isFriend = friends.contains(_userIdToDisplay);
      });
    }
  }

  Future<void> _addFriend() async {
    if (currentUser == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(currentUser!.uid).update({
        'friends': FieldValue.arrayUnion([_userIdToDisplay])
      });
      setState(() {
        _isFriend = true;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add friend: $e')),
        );
      }
    }
  }

  Future<void> _removeFriend() async {
    if (currentUser == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(currentUser!.uid).update({
        'friends': FieldValue.arrayRemove([_userIdToDisplay])
      });
      setState(() {
        _isFriend = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to remove friend: $e')),
        );
      }
    }
  }

  Future<void> _reportUser() async {
    try {
      await FirebaseFirestore.instance.collection('reports').add({
        'reportedItemId': _userIdToDisplay,
        'reportedItemType': 'user',
        'reporterId': currentUser?.uid,
        'reason': 'Abusive behavior', // This could be expanded with a dialog for user input
        'createdAt': Timestamp.now(),
        'status': 'pending',
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User reported successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to report user: $e')),
        );
      }
    }
  }

  Future<void> _deleteAccount() async {
    final bool confirmDelete = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text('Are you sure you want to delete your account? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ?? false;

    if (!confirmDelete) return;

    try {
      // Delete user data from Firestore
      await FirebaseFirestore.instance.collection('users').doc(currentUser!.uid).delete();

      // Delete user from Firebase Authentication
      await currentUser!.delete();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account deleted successfully!')),
        );
        // Navigate to login screen or auth gate
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (ctx) => const AuthGate()), // Assuming AuthGate handles navigation to login
          (Route<dynamic> route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete account: ${e.message}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete account: $e')),
        );
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final bool isCurrentUserProfile = _userIdToDisplay == currentUser?.uid;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(_userIdToDisplay).snapshots(),
      builder: (BuildContext context, AsyncSnapshot<DocumentSnapshot> snapshot) {
        if (snapshot.hasError) return Scaffold(appBar: AppBar(), body: const Center(child: Text('Something went wrong')));
        if (snapshot.connectionState == ConnectionState.waiting) return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
        if (!snapshot.hasData || !snapshot.data!.exists) return Scaffold(appBar: AppBar(), body: const Center(child: Text("User not found.")));

        Map<String, dynamic> data = snapshot.data!.data() as Map<String, dynamic>;
        
        final ProfileModel userProfile = ProfileModel.fromMap(data);

        return Scaffold(
          appBar: AppBar(
            title: Text(isCurrentUserProfile ? 'Meu Perfil' : 'Perfil do Artista'),
            actions: [
              if (isCurrentUserProfile)
                IconButton(
                  icon: const Icon(Icons.edit),
                  tooltip: 'Edit Profile',
                  onPressed: () {
                    // Agora passamos o userProfile que acabamos de criar
                    Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => EditProfileScreen(profile: userProfile)));
                  },
                ),
              if (isCurrentUserProfile)
                IconButton(
                  icon: const Icon(Icons.logout),
                  tooltip: 'Logout',
                  onPressed: () => FirebaseAuth.instance.signOut(),
                )
              else // If not current user's profile, show report, add/remove friend buttons
                Row(
                  children: [
                    if (_isFriend)
                      IconButton(
                        icon: const Icon(Icons.person_remove),
                        tooltip: 'Remove Friend',
                        onPressed: _removeFriend,
                      )
                    else
                      IconButton(
                        icon: const Icon(Icons.person_add),
                        tooltip: 'Add Friend',
                        onPressed: _addFriend,
                      ),
                    IconButton(
                      icon: const Icon(Icons.flag), // Icon for reporting
                      tooltip: 'Report User',
                      onPressed: () => _reportUser(),
                    ),
                  ],
                )
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            children: <Widget>[
              const SizedBox(height: 20),
              CircleAvatar(
                radius: 50, 
                backgroundImage: userProfile.photoUrl != null ? NetworkImage(userProfile.photoUrl!) : null,
                child: userProfile.photoUrl == null ? const Icon(Icons.person, size: 50) : null
              ),
              const SizedBox(height: 10),
              Center(child: Text('@${userProfile.alias}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
              Center(child: Text(data['email'] ?? 'No email', style: const TextStyle(fontSize: 16, color: Colors.grey))),
              const SizedBox(height: 10),
              Center(child: Chip(
                label: Text(userProfile.status),
                backgroundColor: (data['isAvailable'] ?? false) ? Colors.green[100] : Colors.orange[100],
              )),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  _buildStatColumn('Posts', userProfile.postCount),
                  _buildStatColumn('Friends', userProfile.friendCount),
                  _buildStatColumn('Views', userProfile.profileViewCount),
                ],
              ),
              const Divider(height: 30),
              const Text('Instruments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              if ((data['instruments'] as List?)?.isEmpty ?? true) const Center(child: Text("No instruments added yet."))
              else Wrap(spacing: 8.0, runSpacing: 4.0, children: (data['instruments'] as List).map((instrument) => Chip(label: Text(instrument))).toList()),
              const Divider(height: 30),
              const Text('Posts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              // Placeholder for user's own posts
              if (isCurrentUserProfile) ...[
                const Divider(height: 30),
                ElevatedButton(
                  onPressed: _deleteAccount,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Delete Account'),
                ),
                const SizedBox(height: 20),
              ],
            ],
          ),
        );
      },
    );
  }

  Column _buildStatColumn(String label, int number) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(number.toString(), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Container(
          margin: const EdgeInsets.only(top: 4),
          child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: Colors.grey)),
        ),
      ],
    );
  }
}