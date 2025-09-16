import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:musiconnect/features/chat/services/chat_service.dart';
import 'package:musiconnect/features/chat/models/conversation.dart';
import 'package:musiconnect/features/chat/models/message.dart';
import 'package:musiconnect/features/chat/widgets/chat_bubble.dart';

class ChatScreen extends StatefulWidget {
  final Conversation conversation;
  final String recipientId;

  const ChatScreen({super.key, required this.conversation, required this.recipientId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatService _chatService = ChatService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late bool _isEphemeralEnabledForMe;

  @override
  void initState() {
    super.initState();
    _isEphemeralEnabledForMe = widget.conversation.ephemeralEnabled[FirebaseAuth.instance.currentUser!.uid] ?? false;
    // Mark messages as read when entering the chat
    _chatService.markMessagesAsRead(widget.conversation.id, FirebaseAuth.instance.currentUser!.uid);
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    if (_messageController.text.isNotEmpty) {
      await _chatService.sendMessage(
        widget.conversation.id,
        widget.recipientId,
        _messageController.text,
        isEphemeral: _isEphemeralEnabledForMe,
      );
      _messageController.clear();
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _toggleEphemeral() async {
    final String currentUserId = FirebaseAuth.instance.currentUser!.uid;
    setState(() {
      _isEphemeralEnabledForMe = !_isEphemeralEnabledForMe;
    });
    await _chatService.toggleEphemeralMessages(widget.conversation.id, currentUserId, _isEphemeralEnabledForMe);
  }

  void _clearChat() async {
    // Implement confirmation dialog before clearing
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Limpar Conversa'),
          content: const Text('Tem certeza que deseja limpar esta conversa? Esta ação não pode ser desfeita.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              child: const Text('Limpar'),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await _chatService.clearConversation(widget.conversation.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Conversa limpa!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: FutureBuilder<Map<String, dynamic>?>( // Fetch recipient's data for app bar title
          future: _chatService.getUserData(widget.recipientId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
              return Text(snapshot.data?['name'] ?? 'Usuário');
            }
            return const Text('Chat');
          },
        ),
        actions: [
          IconButton(
            icon: Icon(_isEphemeralEnabledForMe ? Icons.timer_off : Icons.timer),
            onPressed: _toggleEphemeral,
            tooltip: _isEphemeralEnabledForMe ? 'Desativar mensagens efêmeras' : 'Ativar mensagens efêmeras (24h)',
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: _clearChat,
            tooltip: 'Limpar conversa',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Message>>(
              stream: _chatService.getMessagesStream(widget.conversation.id),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Erro: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Envie sua primeira mensagem!'));
                }

                final List<Message> messages = snapshot.data!;

                // Scroll to bottom after new messages arrive
                WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

                return ListView.builder(
                  controller: _scrollController,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    return ChatBubble(message: messages[index]);
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Digite sua mensagem...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
                    ),
                    onSubmitted: (value) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8.0),
                FloatingActionButton(
                  onPressed: _sendMessage,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
