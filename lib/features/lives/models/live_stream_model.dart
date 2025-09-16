
import 'package:cloud_firestore/cloud_firestore.dart';

class LiveStream {
  final String id;
  final String title;
  final String hostId;
  final String hostName;
  final bool isLive;
  final String audienceType; // 'friends_only' or 'global'
  final int viewerCount;
  final Timestamp startedAt;

  LiveStream({
    required this.id,
    required this.title,
    required this.hostId,
    required this.hostName,
    required this.isLive,
    required this.audienceType,
    required this.viewerCount,
    required this.startedAt,
  });

  factory LiveStream.fromSnap(DocumentSnapshot snap) {
    var snapshot = snap.data() as Map<String, dynamic>;
    return LiveStream(
      id: snap.id,
      title: snapshot['title'],
      hostId: snapshot['hostId'],
      hostName: snapshot['hostName'],
      isLive: snapshot['isLive'] ?? false,
      audienceType: snapshot['audienceType'] ?? 'global',
      viewerCount: snapshot['viewerCount'] ?? 0,
      startedAt: snapshot['startedAt'],
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'hostId': hostId,
        'hostName': hostName,
        'isLive': isLive,
        'audienceType': audienceType,
        'viewerCount': viewerCount,
        'startedAt': startedAt,
      };
}
