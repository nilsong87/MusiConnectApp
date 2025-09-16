import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:musiconnect/features/groups/models/group_model.dart';

class GroupRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  GroupRepository({FirebaseFirestore? firestore, FirebaseAuth? auth}) 
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  // Referência para a coleção de grupos
  CollectionReference get _groups => _firestore.collection('groups');

  /// Retorna um Stream com a lista de grupos dos quais o usuário atual é membro.
  Stream<List<GroupModel>> getUserGroups() {
    final user = _auth.currentUser;
    if (user == null) {
      // Retorna um stream vazio se não houver usuário logado
      return Stream.value([]);
    }

    return _groups
        .where('members', arrayContains: user.uid)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return GroupModel.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  // --- Métodos futuros ---

  Future<void> createGroup(GroupModel group) async {
    try {
      await _groups.doc(group.id).set(group.toMap());
    } catch (e) {
      // print('Erro ao criar grupo: $e'); // Commented out
      rethrow;
    }
  }

  /// Retorna um Stream com os detalhes de um grupo específico.
  Stream<GroupModel> getGroupDetails(String groupId) {
    return _groups.doc(groupId).snapshots().map((doc) {
      if (doc.exists) {
        return GroupModel.fromMap(doc.data() as Map<String, dynamic>);
      } else {
        throw Exception('Grupo não encontrado.');
      }
    });
  }

  Future<void> joinGroup(String groupId, String userId) async {
    try {
      await _groups.doc(groupId).update({
        'members': FieldValue.arrayUnion([userId]),
      });
    } catch (e) {
      // print('Erro ao entrar no grupo: $e'); // Commented out
      rethrow;
    }
  }

  Future<void> leaveGroup(String groupId, String userId) async {
    try {
      await _groups.doc(groupId).update({
        'members': FieldValue.arrayRemove([userId]),
      });
    } catch (e) {
      // print('Erro ao sair do grupo: $e'); // Commented out
      rethrow;
    }
  }
}
