
import 'package:cloud_firestore/cloud_firestore.dart';

enum JobType { bandSeeking, musicianAvailable }

class JobPostingModel {
  final String id;
  final String authorUid;
  final String authorName;
  final String? authorPhotoUrl;
  final String title;
  final String description;
  final JobType type;
  final List<String> roles; // e.g., ['vocal', 'guitarra', 'bateria']
  final String? location;
  final String? experienceLevel;
  final List<String>? genres;
  final int? bandSize;
  final bool? isAvailable; // For musicians
  final Timestamp createdAt;

  JobPostingModel({
    required this.id,
    required this.authorUid,
    required this.authorName,
    this.authorPhotoUrl,
    required this.title,
    required this.description,
    required this.type,
    required this.roles,
    this.location,
    this.experienceLevel,
    this.genres,
    this.bandSize,
    this.isAvailable,
    required this.createdAt,
  });

  // fromMap para ler do Firestore
  factory JobPostingModel.fromMap(Map<String, dynamic> map) {
    return JobPostingModel(
      id: map['id'] ?? '',
      authorUid: map['authorUid'] ?? '',
      authorName: map['authorName'] ?? '',
      authorPhotoUrl: map['photoUrl'], // Changed from authorPhotoUrl to photoUrl
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      type: (map['type'] == 'bandSeeking') ? JobType.bandSeeking : JobType.musicianAvailable,
      roles: List<String>.from(map['roles'] ?? []),
      location: map['location'],
      experienceLevel: map['experienceLevel'],
      genres: map['genres'] != null ? List<String>.from(map['genres']) : null,
      bandSize: map['bandSize'],
      isAvailable: map['isAvailable'],
      createdAt: map['createdAt'] ?? Timestamp.now(),
    );
  }

  // toMap para escrever no Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'authorUid': authorUid,
      'authorName': authorName,
      'photoUrl': authorPhotoUrl, // Changed from authorPhotoUrl to photoUrl
      'title': title,
      'description': description,
      'type': type == JobType.bandSeeking ? 'bandSeeking' : 'musicianAvailable',
      'roles': roles,
      'location': location,
      'experienceLevel': experienceLevel,
      'genres': genres,
      'bandSize': bandSize,
      'isAvailable': isAvailable,
      'createdAt': createdAt,
    };
  }
}
