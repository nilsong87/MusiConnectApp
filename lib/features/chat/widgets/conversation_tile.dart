import 'package:flutter/material.dart';
import 'package:musiconnect/features/chat/models/conversation.dart';
import 'package:musiconnect/features/chat/services/chat_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ConversationTile extends StatelessWidget {
  final Conversation conversation;
  final VoidCallback onTap;
  final ChatService _chatService = ChatService();

  ConversationTile({super.key, required this.conversation, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final String otherParticipantId = conversation.participants.firstWhere((id) => id != currentUserId);

    return FutureBuilder<Map<String, dynamic>?>( // Fetch other participant's data
      future: _chatService.getUserData(otherParticipantId),
      builder: (context, snapshot) {
        String participantName = 'Usuário Desconhecido';
        if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
          participantName = snapshot.data?['name'] ?? 'Usuário Desconhecido'; // Assuming 'name' field in user doc
        }

        final int unread = conversation.unreadCount[currentUserId] ?? 0;

        return ListTile(
          leading: CircleAvatar(
            // Placeholder for profile picture
            child: Text(participantName.substring(0, 1)),
          ),
          title: Text(participantName),
          subtitle: Text(
            conversation.lastMessage,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: unread > 0
              ? CircleAvatar(
                  radius: 10,
                  backgroundColor: Colors.red,
                  child: Text(
                    unread.toString(),
                    style: TextStyle(color: Colors.white, fontSize: 10),
                  ),
                )
              : null,
          onTap: onTap,
        );
      },
    );
  }
}
