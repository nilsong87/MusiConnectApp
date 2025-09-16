import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../models/live_stream_model.dart' as model;

class LiveStreamRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String> startLiveStream(String title, String audienceType) async {
    try {
      String liveStreamId = const Uuid().v1();
      String hostId = _auth.currentUser!.uid;
      // Fetch hostName from users collection
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(hostId).get();
      String hostName = userDoc['username'] ?? 'Unknown';

      model.LiveStream liveStream = model.LiveStream(
        id: liveStreamId,
        title: title,
        hostId: hostId,
        hostName: hostName,
        isLive: true,
        audienceType: audienceType,
        viewerCount: 0,
        startedAt: Timestamp.now(),
      );

      await _firestore.collection('liveStreams').doc(liveStreamId).set(liveStream.toJson());
      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> endLiveStream(String liveStreamId) async {
    try {
      await _firestore.collection('liveStreams').doc(liveStreamId).update({
        'isLive': false,
      });
    } catch (e) {
      // Consider logging this error properly
    }
  }

  Stream<List<model.LiveStream>> getActiveLiveStreams() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('users')
        .doc(currentUser.uid)
        .snapshots()
        .asyncMap((userDoc) async {
      final friends = List<String>.from(userDoc.data()?['friends'] ?? []);

      final liveStreamsSnap = await _firestore
          .collection('liveStreams')
          .where('isLive', isEqualTo: true)
          .orderBy('startedAt', descending: true)
          .get();

      final liveStreams = liveStreamsSnap.docs.map((doc) => model.LiveStream.fromSnap(doc)).toList();

      return liveStreams.where((stream) {
        if (stream.audienceType == 'friends_only') {
          return friends.contains(stream.hostId) || stream.hostId == currentUser.uid;
        }
        return true; // Global streams are always visible
      }).toList();
    });
  }

  Future<void> incrementViewerCount(String liveStreamId) async {
    try {
      await _firestore.collection('liveStreams').doc(liveStreamId).update({
        'viewerCount': FieldValue.increment(1),
      });
    } catch (e) {
      // Handle error
    }
  }

  Future<void> decrementViewerCount(String liveStreamId) async {
    try {
      await _firestore.collection('liveStreams').doc(liveStreamId).update({
        'viewerCount': FieldValue.increment(-1),
      });
    } catch (e) {
      // Handle error
    }
  }

  Future<void> sendLiveChatMessage(String liveStreamId, String message) async {
    try {
      String senderId = _auth.currentUser!.uid;
      // Fetch senderName from users collection
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(senderId).get();
      String senderName = userDoc['username'] ?? 'Unknown';

      await _firestore
          .collection('liveStreams')
          .doc(liveStreamId)
          .collection('chatMessages')
          .add({
        'senderId': senderId,
        'senderName': senderName,
        'message': message,
        'timestamp': Timestamp.now(),
      });
    } catch (e) {
      // Handle error
    }
  }

  Stream<List<Map<String, dynamic>>> getLiveChatMessages(String liveStreamId) {
    return _firestore
        .collection('liveStreams')
        .doc(liveStreamId)
        .collection('chatMessages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => doc.data()).toList();
    });
  }
}