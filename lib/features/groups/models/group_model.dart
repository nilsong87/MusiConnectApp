import 'package:cloud_firestore/cloud_firestore.dart';

class GroupModel {
  final String id;
  final String name;
  final String description;
  final String creatorUid;
  final List<String> members; // Lista de UIDs dos membros
  final String? groupPhotoUrl;
  final Timestamp createdAt;

  GroupModel({
    required this.id,
    required this.name,
    required this.description,
    required this.creatorUid,
    required this.members,
    this.groupPhotoUrl,
    required this.createdAt,
  });

  // fromMap para ler do Firestore
  factory GroupModel.fromMap(Map<String, dynamic> map) {
    return GroupModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      creatorUid: map['creatorUid'] ?? '',
      members: List<String>.from(map['members'] ?? []),
      groupPhotoUrl: map['groupPhotoUrl'],
      createdAt: map['createdAt'] ?? Timestamp.now(),
    );
  }

  // toMap para escrever no Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'creatorUid': creatorUid,
      'members': members,
      'groupPhotoUrl': groupPhotoUrl,
      'createdAt': createdAt,
    };
  }
}