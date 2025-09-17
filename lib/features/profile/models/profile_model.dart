
class ProfileModel {
  final String uid;
  final String name;
  final String alias; // O @apelido
  final String? photoUrl;
  final String status; // Ex: 'Em uma banda' ou 'Disponível para tocar'
  final int friendCount;
  final int postCount;
  final int profileViewCount;
  final List<String> bandUids; // IDs das bandas em que o usuário está
  final List<String> instruments; // Added

  ProfileModel({
    required this.uid,
    required this.name,
    required this.alias,
    this.photoUrl,
    required this.status,
    required this.friendCount,
    required this.postCount,
    required this.profileViewCount,
    required this.bandUids,
    this.instruments = const [], // Added
  });

  // Método para criar um ProfileModel a partir de um mapa (vindo do Firestore)
  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? map['username'] ?? '',
      alias: map['alias'] ?? map['username'] ?? '',
      photoUrl: map['photoUrl'],
      status: map['status'] ?? 'Disponível para tocar',
      friendCount: (map['friends'] as List?)?.length ?? 0,
      postCount: map['postCount'] ?? 0,
      profileViewCount: map['profileViewCount'] ?? 0,
      bandUids: List<String>.from(map['bandUids'] ?? []),
      instruments: List<String>.from(map['instruments'] ?? []), // Added
    );
  }

  // Método para converter um ProfileModel em um mapa (para enviar ao Firestore)
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'alias': alias,
      'photoUrl': photoUrl,
      'status': status,
      'friendCount': friendCount,
      'postCount': postCount,
      'profileViewCount': profileViewCount,
      'bandUids': bandUids,
      'instruments': instruments, // Added
    };
  }

  // Método para criar uma cópia do modelo com alguns campos atualizados
  ProfileModel copyWith({
    String? uid,
    String? name,
    String? alias,
    String? photoUrl,
    String? status,
    int? friendCount,
    int? postCount,
    int? profileViewCount,
    List<String>? bandUids,
    List<String>? instruments, // Added
  }) {
    return ProfileModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      alias: alias ?? this.alias,
      photoUrl: photoUrl ?? this.photoUrl,
      status: status ?? this.status,
      friendCount: friendCount ?? this.friendCount,
      postCount: postCount ?? this.postCount,
      profileViewCount: profileViewCount ?? this.profileViewCount,
      bandUids: bandUids ?? this.bandUids,
      instruments: instruments ?? this.instruments, // Added
    );
  }
}
