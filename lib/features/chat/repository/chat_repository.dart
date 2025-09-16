import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../models/chat_model.dart' as model;

class ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Send a message
  Future<void> sendMessage(
      String receiverId, String text, bool isEphemeral) async {
    try {
      String senderId = _auth.currentUser!.uid;
      String messageId = const Uuid().v1();
      Timestamp timestamp = Timestamp.now();

      // Create or update conversation
      String conversationId = _getConversationId(senderId, receiverId);
      DocumentSnapshot conversationSnap = await _firestore
          .collection('chats')
          .doc(conversationId)
          .get();

      if (!conversationSnap.exists) {
        // Check if users are friends
        final userDoc = await _firestore.collection('users').doc(senderId).get();
        final friends = List<String>.from(userDoc.data()?['friends'] ?? []);
        final bool areFriends = friends.contains(receiverId);

        // Create new conversation
        await _firestore.collection('chats').doc(conversationId).set(
          model.ChatConversation(
            id: conversationId,
            users: [senderId, receiverId],
            lastMessage: text,
            lastMessageTimestamp: timestamp,
            status: areFriends ? 'active' : 'pending_request',
            ephemeralSetting: 'off', // Default to off
          ).toJson(),
        );
      } else {
        // Update existing conversation
        await _firestore.collection('chats').doc(conversationId).update({
          'lastMessage': text,
          'lastMessageTimestamp': timestamp,
        });
      }

      // Add message to subcollection only if conversation is active
      final conversationData = await _firestore.collection('chats').doc(conversationId).get();
      if (conversationData.data()!['status'] == 'active') {
        await _firestore
            .collection('chats')
            .doc(conversationId)
            .collection('messages')
            .doc(messageId)
            .set(
              model.ChatMessage(
                id: messageId,
                senderId: senderId,
                receiverId: receiverId,
                text: text,
                timestamp: timestamp,
                isEphemeral: isEphemeral,
              ).toJson(),
            );
      }
    } catch (e) {
      // print(e.toString()); // Removed this line
    }
  }

  // Get messages for a conversation
  Stream<List<model.ChatMessage>> getMessages(String otherUserId) {
    String currentUserId = _auth.currentUser!.uid;
    String conversationId = _getConversationId(currentUserId, otherUserId);

    return _firestore
        .collection('chats')
        .doc(conversationId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => model.ChatMessage.fromSnap(doc))
          .toList();
    });
  }

  // Get all conversations for the current user
  Stream<List<model.ChatConversation>> getConversations() {
    String currentUserId = _auth.currentUser!.uid;
    return _firestore
        .collection('chats')
        .where('users', arrayContains: currentUserId)
        .orderBy('lastMessageTimestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => model.ChatConversation.fromSnap(doc))
          .toList();
    });
  }

  // Helper to get a consistent conversation ID
  String _getConversationId(String user1, String user2) {
    return user1.compareTo(user2) < 0 ? '${user1}_$user2' : '${user2}_$user1'; // Fixed braces
  }

  // Chat Requests
  Future<void> sendChatRequest(String receiverId) async {
    String senderId = _auth.currentUser!.uid;
    String conversationId = _getConversationId(senderId, receiverId);

    await _firestore.collection('chats').doc(conversationId).set(
      model.ChatConversation(
        id: conversationId,
        users: [senderId, receiverId],
        lastMessage: 'Chat request sent.',
        lastMessageTimestamp: Timestamp.now(),
        status: 'pending_request',
        ephemeralSetting: 'off',
      ).toJson(),
    );
  }

  Future<void> acceptChatRequest(String conversationId) async {
    await _firestore.collection('chats').doc(conversationId).update({
      'status': 'active',
      'lastMessage': 'Chat request accepted.',
      'lastMessageTimestamp': Timestamp.now(),
    });
  }

  Future<void> rejectChatRequest(String conversationId) async {
    await _firestore.collection('chats').doc(conversationId).delete();
  }

  // Ephemeral Messages
  Future<void> setEphemeralSetting(String conversationId, String setting) async {
    await _firestore.collection('chats').doc(conversationId).update({
      'ephemeralSetting': setting,
    });
  }

  // Clear Conversations (delete all messages in a subcollection)
  Future<void> clearConversation(String conversationId) async {
    final messages = await _firestore
        .collection('chats')
        .doc(conversationId)
        .collection('messages')
        .get();

    for (DocumentSnapshot doc in messages.docs) {
      await doc.reference.delete();
    }
    // Optionally, update last message to indicate cleared
    await _firestore.collection('chats').doc(conversationId).update({
      'lastMessage': 'Conversation cleared.',
      'lastMessageTimestamp': Timestamp.now(),
    });
  }

  // Function to delete ephemeral messages older than 24 hours
  Future<void> deleteExpiredEphemeralMessages() async {
    final twentyFourHoursAgo = Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 24)));

    final conversations = await _firestore.collection('chats').where('ephemeralSetting', isEqualTo: '24h').get();

    for (var conversationDoc in conversations.docs) {
      final messages = await conversationDoc.reference
          .collection('messages')
          .where('isEphemeral', isEqualTo: true)
          .where('timestamp', isLessThan: twentyFourHoursAgo)
          .get();

      for (DocumentSnapshot messageDoc in messages.docs) {
        await messageDoc.reference.delete();
      }
    }
  }
}