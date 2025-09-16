import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:musiconnect/features/chat/services/chat_service.dart';
import 'package:musiconnect/features/chat/models/conversation.dart';
import 'package:musiconnect/features/chat/widgets/conversation_tile.dart';
import 'package:musiconnect/features/chat/views/chat_screen.dart'; // Import ChatScreen

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final ChatService _chatService = ChatService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    final String? currentUserId = _auth.currentUser?.uid;

    if (currentUserId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chats')),
        body: const Center(child: Text('Faça login para ver seus chats.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Chats')),
      body: StreamBuilder<List<Conversation>>(
        stream: _chatService.getConversationsStream(currentUserId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Nenhuma conversa encontrada.'));
          }

          final List<Conversation> conversations = snapshot.data!;

          return ListView.builder(
            itemCount: conversations.length,
            itemBuilder: (context, index) {
              final Conversation conversation = conversations[index];
              final String otherParticipantId = conversation.participants.firstWhere((id) => id != currentUserId);

              return ConversationTile(
                conversation: conversation,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(
                        conversation: conversation,
                        recipientId: otherParticipantId,
                      ),
                    ),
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
