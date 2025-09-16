import 'package:firebase_auth/firebase_auth.dart';

class ChatHelper {
  // Helper to get the current user's ID
  static String? getCurrentUserId() {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  // You can add more chat-related utility functions here as needed.
  // For example, functions to format timestamps, or determine conversation IDs.

  // Generates a consistent conversation ID from two user IDs
  static String generateConversationId(String userId1, String userId2) {
    List<String> participants = [userId1, userId2]..sort();
    return participants.join('_');
  }
}
