import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:musiconnect/features/chat/screens/chat_screen.dart';
import 'package:musiconnect/features/chat/repository/chat_repository.dart'; // Added
import 'package:musiconnect/features/chat/models/chat_model.dart' as model; // Added

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final User? currentUser = FirebaseAuth.instance.currentUser;
    final ChatRepository chatRepository = ChatRepository(); // Added

    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversas'),
      ),
      body: StreamBuilder<List<model.ChatConversation>>( // Modified
        stream: chatRepository.getConversations(), // Modified
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No conversations yet.'));
          }

          final conversations = snapshot.data!; // Modified

          return ListView.builder(
            itemCount: conversations.length,
            itemBuilder: (context, index) {
              final conversation = conversations[index]; // Modified
              final List<String> users = conversation.users; // Modified
              final otherUserId = users.firstWhere((id) => id != currentUser!.uid);

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance.collection('users').doc(otherUserId).get(),
                builder: (context, userSnapshot) {
                  if (!userSnapshot.hasData) {
                    return const ListTile(title: Text('Loading...'));
                  }
                  final userData = userSnapshot.data!.data() as Map<String, dynamic>;
                  final String username = userData['username'] ?? 'user';

                  return ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(username),
                    subtitle: Text(
                      conversation.status == 'pending_request'
                          ? 'Chat Request from $username'
                          : conversation.lastMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: conversation.status == 'pending_request'
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.check, color: Colors.green),
                                onPressed: () async {
                                  await chatRepository.acceptChatRequest(conversation.id);
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, color: Colors.red),
                                onPressed: () async {
                                  await chatRepository.rejectChatRequest(conversation.id);
                                },
                              ),
                            ],
                          )
                        : Text(
                            (conversation.lastMessageTimestamp.toDate()).toLocal().toString().split(' ')[1].substring(0, 5),
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                    onTap: () {
                      if (conversation.status == 'active') {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (ctx) => ChatScreen(otherUserId: otherUserId),
                        ));
                      }
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}