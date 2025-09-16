import 'package:flutter/material.dart';
import 'package:musiconnect/features/groups/models/group_model.dart';
import 'package:musiconnect/features/groups/repository/group_repository.dart';
import 'package:musiconnect/features/groups/screens/create_group_screen.dart';
import 'package:musiconnect/features/groups/screens/group_screen.dart';

class GroupsScreen extends StatelessWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GroupRepository groupRepository = GroupRepository();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Trupes'),
      ),
      body: StreamBuilder<List<GroupModel>>(
        stream: groupRepository.getUserGroups(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Você ainda não faz parte de uma trupe.'));
          }

          var groups = snapshot.data!;

          return ListView.builder(
            itemCount: groups.length,
            itemBuilder: (context, index) {
              var group = groups[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: group.groupPhotoUrl != null 
                      ? NetworkImage(group.groupPhotoUrl!)
                      : null,
                  child: group.groupPhotoUrl == null ? const Icon(Icons.groups) : null,
                ),
                title: Text(group.name),
                subtitle: Text('${group.members.length} membros'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GroupScreen(groupId: group.id),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateGroupScreen()),
          );
        },
        tooltip: 'Criar Trupe',
        child: const Icon(Icons.add),
      ),
    );
  }
}