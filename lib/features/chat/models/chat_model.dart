
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String id;
  final String senderId;
  final String receiverId;
  final String text;
  final Timestamp timestamp;
  final bool isEphemeral;
  final bool read;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.timestamp,
    this.isEphemeral = false,
    this.read = false,
  });

  factory ChatMessage.fromSnap(DocumentSnapshot snap) {
    var snapshot = snap.data() as Map<String, dynamic>;
    return ChatMessage(
      id: snap.id,
      senderId: snapshot['senderId'],
      receiverId: snapshot['receiverId'],
      text: snapshot['text'],
      timestamp: snapshot['timestamp'],
      isEphemeral: snapshot['isEphemeral'] ?? false,
      read: snapshot['read'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'senderId': senderId,
        'receiverId': receiverId,
        'text': text,
        'timestamp': timestamp,
        'isEphemeral': isEphemeral,
        'read': read,
      };
}

class ChatConversation {
  final String id;
  final List<String> users;
  final String lastMessage;
  final Timestamp lastMessageTimestamp;
  final String status; // e.g., 'active', 'pending_request'
  final String ephemeralSetting; // e.g., 'off', '24h'

  ChatConversation({
    required this.id,
    required this.users,
    required this.lastMessage,
    required this.lastMessageTimestamp,
    required this.status,
    required this.ephemeralSetting,
  });

  factory ChatConversation.fromSnap(DocumentSnapshot snap) {
    var snapshot = snap.data() as Map<String, dynamic>;
    return ChatConversation(
      id: snap.id,
      users: List<String>.from(snapshot['users']),
      lastMessage: snapshot['lastMessage'],
      lastMessageTimestamp: snapshot['lastMessageTimestamp'],
      status: snapshot['status'] ?? 'active',
      ephemeralSetting: snapshot['ephemeralSetting'] ?? 'off',
    );
  }

  Map<String, dynamic> toJson() => {
        'users': users,
        'lastMessage': lastMessage,
        'lastMessageTimestamp': lastMessageTimestamp,
        'status': status,
        'ephemeralSetting': ephemeralSetting,
      };
}
