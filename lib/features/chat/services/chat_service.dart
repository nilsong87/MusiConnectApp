import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:musiconnect/features/chat/models/message.dart';
import 'package:musiconnect/features/chat/models/conversation.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  // --- Conversation Management ---

  Stream<List<Conversation>> getConversationsStream(String userId) {
    return _firestore
        .collection('conversations')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTimestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Conversation.fromFirestore(doc)).toList();
    });
  }

  Future<Conversation> createOrGetConversation(String recipientId) async {
    final String currentUserId = currentUser!.uid;
    final List<String> participants = [currentUserId, recipientId]..sort();
    final String conversationId = participants.join('_');

    final doc = await _firestore.collection('conversations').doc(conversationId).get();

    if (doc.exists) {
      return Conversation.fromFirestore(doc);
    } else {
      // Create new conversation
      final newConversation = Conversation(
        id: conversationId,
        participants: participants,
        lastMessage: '',
        lastMessageTimestamp: DateTime.now(),
        unreadCount: {currentUserId: 0, recipientId: 0},
        status: 'active', // Default to active, can be 'pending' for non-friends
        ephemeralEnabled: {currentUserId: false, recipientId: false},
      );
      await _firestore.collection('conversations').doc(conversationId).set(newConversation.toFirestore());
      return newConversation;
    }
  }

  Future<void> sendChatRequest(String recipientId) async {
    final String currentUserId = currentUser!.uid;
    final List<String> participants = [currentUserId, recipientId]..sort();
    final String conversationId = participants.join('_');

    final newConversation = Conversation(
      id: conversationId,
      participants: participants,
      lastMessage: 'Solicitação de chat enviada.',
      lastMessageTimestamp: DateTime.now(),
      unreadCount: {currentUserId: 0, recipientId: 1}, // Recipient has 1 unread request
      status: 'pending',
      ephemeralEnabled: {currentUserId: false, recipientId: false},
    );
    await _firestore.collection('conversations').doc(conversationId).set(newConversation.toFirestore());
  }

  Future<void> acceptChatRequest(String conversationId) async {
    await _firestore.collection('conversations').doc(conversationId).update({
      'status': 'active',
      'lastMessage': 'Solicitação de chat aceita.',
      'lastMessageTimestamp': Timestamp.now(),
    });
  }

  // --- Message Management ---

  Stream<List<Message>> getMessagesStream(String conversationId) {
    return _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Message.fromFirestore(doc)).toList();
    });
  }

  Future<void> sendMessage(String conversationId, String recipientId, String messageContent, {bool isEphemeral = false}) async {
    final String currentUserId = currentUser!.uid;
    final String messageId = _firestore.collection('conversations').doc(conversationId).collection('messages').doc().id;

    final newMessage = Message(
      id: messageId,
      senderId: currentUserId,
      receiverId: recipientId, // This might be the other participant's ID
      content: messageContent,
      timestamp: DateTime.now(),
      isEphemeral: isEphemeral,
    );

    await _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .doc(messageId)
        .set(newMessage.toFirestore());

    // Update last message and unread count in conversation
    await _firestore.collection('conversations').doc(conversationId).update({
      'lastMessage': messageContent,
      'lastMessageTimestamp': Timestamp.now(),
      'unreadCount.$recipientId': FieldValue.increment(1), // Increment recipient's unread count
    });
  }

  Future<void> markMessagesAsRead(String conversationId, String userId) async {
    await _firestore.collection('conversations').doc(conversationId).update({
      'unreadCount.$userId': 0,
    });
  }

  Future<void> clearConversation(String conversationId) async {
    // This will delete all messages for the current user's view.
    // For a complete deletion for both users, a Cloud Function would be better.
    final messages = await _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .get();

    for (DocumentSnapshot doc in messages.docs) {
      await doc.reference.delete();
    }
    // Optionally, update the conversation's last message to indicate it was cleared
    await _firestore.collection('conversations').doc(conversationId).update({
      'lastMessage': 'Conversa limpa.',
      'lastMessageTimestamp': Timestamp.now(),
    });
  }

  Future<void> toggleEphemeralMessages(String conversationId, String userId, bool enable) async {
    await _firestore.collection('conversations').doc(conversationId).update({
      'ephemeralEnabled.$userId': enable,
    });
    // Note: Actual deletion of ephemeral messages after 24h is best handled by a Firebase Cloud Function.
    // This client-side toggle only sets a flag.
  }

  // Helper to get user data (e.g., name, profile pic) for display
  // You'll need to implement this based on your user model/collection
  Future<Map<String, dynamic>?> getUserData(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    return doc.data();
  }
}
