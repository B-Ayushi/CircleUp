import 'package:circleup/models/user_presence.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PresenceService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _presence =>
      _firestore.collection('userPresence');

  Future<void> setOnline(String userId) async {
    await _presence.doc(userId).set(
      {
        'userId': userId,
        'isOnline': true,
        'lastSeen': Timestamp.now(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> setOffline(String userId) async {
    await _presence.doc(userId).set(
      {
        'userId': userId,
        'isOnline': false,
        'lastSeen': Timestamp.now(),
      },
      SetOptions(merge: true),
    );
  }

  Stream<UserPresence?> streamPresence(String userId) {
    return _presence.doc(userId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return UserPresence.fromMap(doc.data()!);
    });
  }
}
