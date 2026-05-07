import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class BlockStatus {
  const BlockStatus({
    required this.iBlockedThem,
    required this.theyBlockedMe,
  });

  final bool iBlockedThem;
  final bool theyBlockedMe;

  bool get isBlocked => iBlockedThem || theyBlockedMe;
}

class SafetyService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  CollectionReference<Map<String, dynamic>> get _reports =>
      _firestore.collection('reports');

  CollectionReference<Map<String, dynamic>> get _blockedUsers =>
      _firestore.collection('blockedUsers');

  Future<void> reportUser({
    required String reportedByUserId,
    required String reportedByUserName,
    required String reportedUserId,
    required String reportedUserName,
    required String reason,
    required String details,
  }) async {
    final id = _uuid.v4();

    await _reports.doc(id).set({
      'id': id,
      'reportedByUserId': reportedByUserId,
      'reportedByUserName': reportedByUserName,
      'reportedUserId': reportedUserId,
      'reportedUserName': reportedUserName,
      'reason': reason,
      'details': details,
      'createdAt': Timestamp.now(),
      'status': 'open',
    });
  }

  Future<void> blockUser({
    required String blockedByUserId,
    required String blockedByUserName,
    required String blockedUserId,
    required String blockedUserName,
  }) async {
    final id = '${blockedByUserId}_$blockedUserId';

    await _blockedUsers.doc(id).set({
      'id': id,
      'blockedByUserId': blockedByUserId,
      'blockedByUserName': blockedByUserName,
      'blockedUserId': blockedUserId,
      'blockedUserName': blockedUserName,
      'createdAt': Timestamp.now(),
    }, SetOptions(merge: true));
  }

  Future<void> unblockUser({
    required String blockedByUserId,
    required String blockedUserId,
  }) async {
    final id = '${blockedByUserId}_$blockedUserId';
    await _blockedUsers.doc(id).delete();
  }

  Future<BlockStatus> getBlockStatus({
    required String currentUserId,
    required String otherUserId,
  }) async {
    final iBlockedDoc =
        await _blockedUsers.doc('${currentUserId}_$otherUserId').get();

    final theyBlockedDoc =
        await _blockedUsers.doc('${otherUserId}_$currentUserId').get();

    return BlockStatus(
      iBlockedThem: iBlockedDoc.exists,
      theyBlockedMe: theyBlockedDoc.exists,
    );
  }

  Stream<BlockStatus> streamBlockStatus({
    required String currentUserId,
    required String otherUserId,
  }) {
    return _blockedUsers.snapshots().map((snapshot) {
      var iBlockedThem = false;
      var theyBlockedMe = false;

      for (final doc in snapshot.docs) {
        final data = doc.data();

        final blockedBy = data['blockedByUserId'];
        final blockedUser = data['blockedUserId'];

        if (blockedBy == currentUserId && blockedUser == otherUserId) {
          iBlockedThem = true;
        }

        if (blockedBy == otherUserId && blockedUser == currentUserId) {
          theyBlockedMe = true;
        }
      }

      return BlockStatus(
        iBlockedThem: iBlockedThem,
        theyBlockedMe: theyBlockedMe,
      );
    });
  }

  Future<bool> isBlocked({
    required String userA,
    required String userB,
  }) async {
    final status = await getBlockStatus(
      currentUserId: userA,
      otherUserId: userB,
    );

    return status.isBlocked;
  }
}
