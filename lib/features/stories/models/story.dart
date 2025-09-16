import 'package:cloud_firestore/cloud_firestore.dart';

class Story {
  final String id;
  final String userId;
  final String videoUrl;
  final Timestamp createdAt;
  final List<dynamic> viewers;

  Story({
    required this.id,
    required this.userId,
    required this.videoUrl,
    required this.createdAt,
    required this.viewers,
  });

  factory Story.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Story(
      id: doc.id,
      userId: data['userId'] ?? '',
      videoUrl: data['videoUrl'] ?? '',
      createdAt: data['createdAt'] is Timestamp ? data['createdAt'] : Timestamp.now(),
      viewers: data['viewers'] ?? [],
    );
  }
}