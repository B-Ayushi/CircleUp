import 'package:circleup/models/active_activity.dart';
import 'package:circleup/models/match_request.dart';
import 'package:circleup/services/active_activity_service.dart';
import 'package:circleup/services/notification_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class MatchRequestService {
  MatchRequestService(
    this._activeActivityService,
    this._notificationService,
  );

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ActiveActivityService _activeActivityService;
  final NotificationService _notificationService;
  final Uuid _uuid = const Uuid();

  CollectionReference<Map<String, dynamic>> get _requests =>
      _firestore.collection('matchRequests');

  Future<void> createMatchRequest({
    required String requesterId,
    required String requesterName,
    required String receiverId,
    required String receiverName,
    required int compatibility,
    required List<String> selectedActivities,
    required String timeLabel,
    required bool isBudgetOuting,
    required double maxBudget,
  }) async {
    final id = _uuid.v4();

    await _requests.doc(id).set({
      'id': id,
      'requesterId': requesterId,
      'requesterName': requesterName,
      'receiverId': receiverId,
      'receiverName': receiverName,
      'compatibility': compatibility,
      'selectedActivities': selectedActivities,
      'timeLabel': timeLabel,
      'isBudgetOuting': isBudgetOuting,
      'maxBudget': maxBudget,
      'status': 'pending',
      'createdAt': Timestamp.now(),
    });

    await _notificationService.createNotification(
      userId: receiverId,
      title: '$requesterName wants to match with you',
      body: 'Compatibility: $compatibility%. Check their request and go ahead.',
      type: 'match_request',
      data: {
        'matchRequestId': id,
      },
    );
  }

  Stream<MatchRequest?> streamRequest(String requestId) {
    return _requests.doc(requestId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return MatchRequest.fromMap(doc.data()!);
    });
  }

  Future<void> acceptRequest(String requestId) async {
    final doc = await _requests.doc(requestId).get();

    if (!doc.exists || doc.data() == null) return;

    final request = MatchRequest.fromMap(doc.data()!);

    if (request.status != 'pending') return;

    final activityId = _buildRoomId(request.requesterId, request.receiverId);

    final activity = ActiveActivity(
      id: activityId,
      currentUserId: request.requesterId,
      currentUserName: request.requesterName,
      currentUserPhotoUrl: null,
      matchedUserId: request.receiverId,
      matchedUserName: request.receiverName,
      matchedUserPhotoUrl: null,
      selectedActivities: request.selectedActivities,
      budgetMode: request.isBudgetOuting,
      maxBudget: request.maxBudget,
      compatibilityPercentage: request.compatibility,
      status: 'active',
      createdAt: DateTime.now(),
      timeLabel: request.timeLabel,
      participants: [
        request.requesterId,
        request.receiverId,
      ],
    );

    await _requests.doc(requestId).update({
      'status': 'accepted',
      'updatedAt': Timestamp.now(),
    });

    await _activeActivityService.createActiveActivity(activity);
  }

  Future<void> rejectRequest(String requestId) async {
    final doc = await _requests.doc(requestId).get();

    if (!doc.exists || doc.data() == null) return;

    final request = MatchRequest.fromMap(doc.data()!);

    await _requests.doc(requestId).update({
      'status': 'rejected',
      'updatedAt': Timestamp.now(),
    });

    await _notificationService.createNotification(
      userId: request.requesterId,
      title: 'Match request rejected',
      body: '${request.receiverName} did not go ahead with the match.',
      type: 'match_request_rejected',
    );
  }

  String _buildRoomId(String a, String b) {
    final ids = [a, b]..sort();
    return ids.join('_');
  }
}
