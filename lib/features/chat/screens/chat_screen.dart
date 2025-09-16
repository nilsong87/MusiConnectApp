import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:musiconnect/features/chat/repository/chat_repository.dart';
import 'package:musiconnect/features/chat/models/chat_model.dart' as model;

class ChatScreen extends StatefulWidget {
  final String otherUserId;

  const ChatScreen({super.key, required this.otherUserId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final User? currentUser = FirebaseAuth.instance.currentUser;
  final ChatRepository _chatRepository = ChatRepository();
  bool _isEphemeral = false;
  String _conversationId = '';

  @override
  void initState() {
    super.initState();
    _getConversationId();
  }

  Future<void> _getConversationId() async {
    if (currentUser == null) return;
    String user1 = currentUser!.uid;
    String user2 = widget.otherUserId;
    _conversationId = user1.compareTo(user2) < 0 ? '${user1}_$user2' : '${user2}_$user1'; // Fixed braces
    setState(() {});
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) {
      return;
    }

    final message = _messageController.text.trim();
    _messageController.clear();

    await _chatRepository.sendMessage(
      widget.otherUserId,
      message,
      _isEphemeral,
    );
  }

  Future<void> _clearConversation() async {
    if (_conversationId.isEmpty) return;
    await _chatRepository.clearConversation(_conversationId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat with ${widget.otherUserId}'),
        actions: [
          IconButton(
            icon: Icon(_isEphemeral ? Icons.visibility_off : Icons.visibility),
            onPressed: () {
              setState(() {
                _isEphemeral = !_isEphemeral;
              });
              // Optionally, update ephemeral setting in Firestore for the conversation
              // _chatRepository.setEphemeralSetting(_conversationId, _isEphemeral ? '24h' : 'off');
            },
            tooltip: 'Toggle Ephemeral Messages',
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: _clearConversation,
            tooltip: 'Clear Conversation',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _conversationId.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : StreamBuilder<List<model.ChatMessage>>(
                    stream: _chatRepository.getMessages(widget.otherUserId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(child: Text('No messages yet.'));
                      }

                      final messages = snapshot.data!;

                      return ListView.builder(
                        reverse: true,
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final message = messages[index];
                          final isMe = message.senderId == currentUser!.uid;
                          return Align(
                            alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isMe ? Theme.of(context).colorScheme.primary : Colors.grey[300],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    message.text,
                                    style: TextStyle(color: isMe ? Colors.white : Colors.black),
                                  ),
                                  if (message.isEphemeral)
                                    const Text(
                                      '(Ephemeral)',
                                      style: TextStyle(fontSize: 10, color: Colors.redAccent),
                                    ),
                                  Text(
                                    (message.timestamp.toDate()).toLocal().toString().split(' ')[1].substring(0, 5),
                                    style: TextStyle(fontSize: 10, color: isMe ? Colors.white70 : Colors.black54),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
          Padding( // Removed '+' sign here
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
