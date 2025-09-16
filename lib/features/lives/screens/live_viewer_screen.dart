
import 'package:flutter/material.dart';
import 'package:musiconnect/features/lives/repository/live_stream_repository.dart';
import 'package:musiconnect/features/lives/models/live_stream_model.dart' as model;
import 'package:firebase_auth/firebase_auth.dart';

class LiveViewerScreen extends StatefulWidget {
  final String liveStreamId;
  const LiveViewerScreen({super.key, required this.liveStreamId});

  @override
  State<LiveViewerScreen> createState() => _LiveViewerScreenState();
}

class _LiveViewerScreenState extends State<LiveViewerScreen> {
  final LiveStreamRepository _liveStreamRepository = LiveStreamRepository();
  final TextEditingController _chatMessageController = TextEditingController();
  final User? currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _liveStreamRepository.incrementViewerCount(widget.liveStreamId);
  }

  @override
  void dispose() {
    _liveStreamRepository.decrementViewerCount(widget.liveStreamId);
    _chatMessageController.dispose();
    super.dispose();
  }

  void _sendChatMessage() async {
    if (_chatMessageController.text.isEmpty) return;
    await _liveStreamRepository.sendLiveChatMessage(
      widget.liveStreamId,
      _chatMessageController.text,
    );
    _chatMessageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Stream'),
      ),
      body: StreamBuilder<model.LiveStream>(
        stream: _liveStreamRepository.getActiveLiveStreams().map((streams) => streams.firstWhere((stream) => stream.id == widget.liveStreamId)),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || !snapshot.data!.isLive) {
            return const Center(child: Text('Live stream has ended.'));
          }

          final liveStream = snapshot.data!;

          return Column(
            children: [
              // Placeholder for live video
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Container(
                  color: Colors.black,
                  child: Center(
                    child: Text(
                      'Live Video Placeholder\nViewers: ${liveStream.viewerCount}',
                      style: const TextStyle(color: Colors.white, fontSize: 20),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  liveStream.title,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  'Host: ${liveStream.hostName}',
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<Map<String, dynamic>>>(
                  stream: _liveStreamRepository.getLiveChatMessages(widget.liveStreamId),
                  builder: (context, chatSnapshot) {
                    if (chatSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (chatSnapshot.hasError) {
                      return Center(child: Text('Error loading chat: ${chatSnapshot.error}'));
                    }
                    if (!chatSnapshot.hasData || chatSnapshot.data!.isEmpty) {
                      return const Center(child: Text('No chat messages yet.'));
                    }

                    final messages = chatSnapshot.data!;

                    return ListView.builder(
                      reverse: true,
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        return ListTile(
                          title: Text(message['message']),
                          subtitle: Text(message['senderName'] ?? 'Unknown'),
                        );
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
                        controller: _chatMessageController,
                        decoration: const InputDecoration(
                          hintText: 'Send a message...',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.send),
                      onPressed: _sendChatMessage,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
