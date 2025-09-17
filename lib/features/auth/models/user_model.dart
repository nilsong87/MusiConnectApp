import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String name;
  final String username; // @apelido
  final String? profileImageUrl;
  final String? bio;
  final bool isBand; // True if it's a band account
  final List<String> friends;
  final List<String> groups;
  final String? bandStatus; // e.g., 'in_band', 'available'
  final int postCount;
  final int profileViewCount;
  final DateTime createdAt;
  final List<String> instruments; // Added

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.username,
    this.profileImageUrl,
    this.bio,
    this.isBand = false,
    this.friends = const [],
    this.groups = const [],
    this.bandStatus,
    this.postCount = 0,
    this.profileViewCount = 0,
    required this.createdAt,
    this.instruments = const [], // Added
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      username: data['username'] ?? '',
      profileImageUrl: data['profileImageUrl'],
      bio: data['bio'],
      isBand: data['isBand'] ?? false,
      friends: List<String>.from(data['friends'] ?? []),
      groups: List<String>.from(data['groups'] ?? []),
      bandStatus: data['bandStatus'],
      postCount: data['postCount'] ?? 0,
      profileViewCount: data['profileViewCount'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      instruments: List<String>.from(data['instruments'] ?? []), // Added
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'name': name,
      'username': username,
      'profileImageUrl': profileImageUrl,
      'bio': bio,
      'isBand': isBand,
      'friends': friends,
      'groups': groups,
      'bandStatus': bandStatus,
      'postCount': postCount,
      'profileViewCount': profileViewCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'instruments': instruments, // Added
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? name,
    String? username,
    String? profileImageUrl,
    String? bio,
    bool? isBand,
    List<String>? friends,
    List<String>? groups,
    String? bandStatus,
    int? postCount,
    int? profileViewCount,
    DateTime? createdAt,
    List<String>? instruments, // Added
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      username: username ?? this.username,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      bio: bio ?? this.bio,
      isBand: isBand ?? this.isBand,
      friends: friends ?? this.friends,
      groups: groups ?? this.groups,
      bandStatus: bandStatus ?? this.bandStatus,
      postCount: postCount ?? this.postCount,
      profileViewCount: profileViewCount ?? this.profileViewCount,
      createdAt: createdAt ?? this.createdAt,
      instruments: instruments ?? this.instruments, // Added
    );
  }
}
