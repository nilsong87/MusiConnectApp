import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:musiconnect/features/chat/models/message.dart';

class ChatBubble extends StatelessWidget {
  final Message message;

  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final bool isCurrentUser = message.senderId == FirebaseAuth.instance.currentUser?.uid;

    return Align(
      alignment: isCurrentUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: isCurrentUser ? Colors.blue[200] : Colors.grey[300],
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12.0),
            topRight: const Radius.circular(12.0),
            bottomLeft: isCurrentUser ? const Radius.circular(12.0) : Radius.zero,
            bottomRight: isCurrentUser ? Radius.zero : const Radius.circular(12.0),
          ),
        ),
        child: Column(
          crossAxisAlignment: isCurrentUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              message.content,
              style: TextStyle(color: isCurrentUser ? Colors.black87 : Colors.black87),
            ),
            const SizedBox(height: 4.0),
            Text(
              '${message.timestamp.hour}:${message.timestamp.minute.toString().padLeft(2, '0')}',
              style: TextStyle(color: Colors.black54, fontSize: 10.0),
            ),
            if (message.isEphemeral) // Visual indicator for ephemeral messages
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  'Mensagem efêmera',
                  style: TextStyle(color: Colors.red[700], fontSize: 9.0, fontStyle: FontStyle.italic),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
