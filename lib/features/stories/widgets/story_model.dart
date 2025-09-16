import 'package:cloud_firestore/cloud_firestore.dart';

class Story {
  final String id;
  final String userId;
  final String videoUrl;
  final String caption;
  final Timestamp createdAt;
  final List<String> views;

  Story({
    required this.id,
    required this.userId,
    required this.videoUrl,
    required this.caption,
    required this.createdAt,
    required this.views,
  });

  factory Story.fromDocument(DocumentSnapshot doc) {
    return Story(
      id: doc.id,
      userId: doc['userId'],
      videoUrl: doc['videoUrl'],
      caption: doc['caption'] ?? '',
      createdAt: doc['createdAt'],
      views: List<String>.from(doc['views'] ?? []),
    );
  }
}
