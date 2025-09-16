import 'package:flutter/material.dart';
import 'package:musiconnect/features/auth/models/user_model.dart';

class ProfileHeader extends StatelessWidget {
  final UserModel user;

  const ProfileHeader({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30.0),
          bottomRight: Radius.circular(30.0),
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundImage: user.profileImageUrl != null
                ? NetworkImage(user.profileImageUrl!) as ImageProvider
                : null,
            child: user.profileImageUrl == null ? const Icon(Icons.person, size: 60) : null,
          ),
          const SizedBox(height: 16),
          Text(
            user.name,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          Text(
            '@${user.username.replaceAll('@', '')}',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          if (user.bio != null && user.bio!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                user.bio!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatColumn('Amigos', user.friends.length),
              _buildStatColumn('Posts', user.postCount),
              _buildStatColumn('Visualizações', user.profileViewCount),
            ],
          ),
          const SizedBox(height: 16),
          if (user.isBand && user.bandStatus != null)
            Chip(
              label: Text(
                user.bandStatus == 'in_band' ? 'Em Banda' : 'Disponível para Tocar',
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: user.bandStatus == 'in_band' ? Colors.purple : Colors.green,
            ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, int count) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
      ],
    );
  }
}
