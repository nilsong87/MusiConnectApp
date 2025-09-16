import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String authorId;
  final String content;
  final Timestamp timestamp; // Renamed from createdAt
  final List<String> likes;
  final String? imageUrl;
  final String? videoUrl;
  final String? audioUrl;
  final String? groupId;
  final int commentCount; // Added

  PostModel({
    required this.id,
    required this.authorId,
    required this.content,
    required this.timestamp, // Renamed from createdAt
    required this.likes,
    this.imageUrl,
    this.videoUrl,
    this.audioUrl,
    this.groupId,
    this.commentCount = 0, // Added with default value
  });

  factory PostModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return PostModel(
      id: doc.id,
      authorId: data['authorId'] ?? '',
      content: data['content'] ?? '',
      timestamp: data['createdAt'] ?? Timestamp.now(), // Still reading from 'createdAt'
      likes: List<String>.from(data['likes'] ?? []),
      imageUrl: data['imageUrl'],
      videoUrl: data['videoUrl'],
      audioUrl: data['audioUrl'],
      groupId: data['groupId'],
      commentCount: data['commentCount'] ?? 0, // Reading commentCount
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'authorId': authorId,
      'content': content,
      'createdAt': timestamp, // Still writing to 'createdAt'
      'likes': likes,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'audioUrl': audioUrl,
      'groupId': groupId,
      'commentCount': commentCount, // Writing commentCount
    };
  }

  PostModel copyWith({
    String? id,
    String? authorId,
    String? content,
    Timestamp? timestamp, // Renamed from createdAt
    List<String>? likes,
    String? imageUrl,
    String? videoUrl,
    String? audioUrl,
    String? groupId,
    int? commentCount, // Added
  }) {
    return PostModel(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp, // Renamed from createdAt
      likes: likes ?? this.likes,
      imageUrl: imageUrl ?? this.imageUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      audioUrl: audioUrl ?? this.audioUrl,
      groupId: groupId ?? this.groupId,
      commentCount: commentCount ?? this.commentCount, // Added
    );
  }
}