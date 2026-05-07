import 'package:circleup/models/active_activity.dart';
import 'package:circleup/services/notification_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ActiveActivityService {
  ActiveActivityService(this._notificationService);

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService;

  CollectionReference<Map<String, dynamic>> get _activeActivities =>
      _firestore.collection('activeActivities');

  Future<void> createActiveActivity(ActiveActivity activity) async {
    final data = activity.toMap();

    data.addAll({
      'participants': [activity.currentUserId, activity.matchedUserId],
      'status': 'active',
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
      'changeRequestStatus': null,
      'requestedTimeLabel': null,
      'requestedByUserId': null,
    });

    await _activeActivities.doc(activity.id).set(
          data,
          SetOptions(merge: true),
        );

    await _notificationService.createNotification(
      userId: activity.matchedUserId,
      title: 'New match confirmed',
      body: '${activity.currentUserName} wants to go ahead with you.',
      type: 'match_confirmed',
    );

    await _notificationService.createNotification(
      userId: activity.currentUserId,
      title: 'Match confirmed',
      body: 'You are now matched with ${activity.matchedUserName}.',
      type: 'match_confirmed',
    );
  }

  Stream<ActiveActivity?> streamActiveActivityForUser(String userId) {
    return _activeActivities
        .where('participants', arrayContains: userId)
        .where('status', isEqualTo: 'active')
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      return ActiveActivity.fromMap(snapshot.docs.first.data());
    });
  }

  Future<void> completeActivity(String activityId) async {
    final doc = await _activeActivities.doc(activityId).get();
    if (!doc.exists || doc.data() == null) return;

    final activity = ActiveActivity.fromMap(doc.data()!);

    await _activeActivities.doc(activityId).update({
      'status': 'completed',
      'completedAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    });

    await _notificationService.createNotification(
      userId: activity.currentUserId,
      title: 'Activity completed',
      body: 'Your activity with ${activity.matchedUserName} was completed.',
      type: 'activity_completed',
    );

    await _notificationService.createNotification(
      userId: activity.matchedUserId,
      title: 'Activity completed',
      body: 'Your activity with ${activity.currentUserName} was completed.',
      type: 'activity_completed',
    );
  }

  Stream<List<ActiveActivity>> streamCompletedActivitiesForUser(String userId) {
    return _activeActivities
        .where('participants', arrayContains: userId)
        .where('status', isEqualTo: 'completed')
        .snapshots()
        .map((snapshot) {
      final activities = snapshot.docs
          .map((doc) => ActiveActivity.fromMap(doc.data()))
          .toList();

      activities.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return activities;
    });
  }

  Stream<List<ActiveActivity>> streamAllActiveActivitiesForUser(
    String userId,
  ) {
    return _activeActivities
        .where('participants', arrayContains: userId)
        .where('status', isEqualTo: 'active')
        .snapshots()
        .map((snapshot) {
      final activities = snapshot.docs
          .map((doc) => ActiveActivity.fromMap(doc.data()))
          .toList();

      activities.sort(
        (a, b) => b.createdAt.compareTo(a.createdAt),
      );

      return activities;
    });
  }

  Future<void> requestActivityTimeChange({
    required String activityId,
    required String requestedByUserId,
    required String newTimeLabel,
  }) async {
    final doc = await _activeActivities.doc(activityId).get();
    if (!doc.exists || doc.data() == null) return;

    final activity = ActiveActivity.fromMap(doc.data()!);

    final receiverId = requestedByUserId == activity.currentUserId
        ? activity.matchedUserId
        : activity.currentUserId;

    final requesterName = requestedByUserId == activity.currentUserId
        ? activity.currentUserName
        : activity.matchedUserName;

    await _activeActivities.doc(activityId).update({
      'requestedTimeLabel': newTimeLabel,
      'requestedByUserId': requestedByUserId,
      'changeRequestStatus': 'pending',
      'updatedAt': DateTime.now().toIso8601String(),
    });

    await _notificationService.createNotification(
      userId: receiverId,
      title: 'Date/time change requested',
      body: '$requesterName requested a new time: $newTimeLabel',
      type: 'time_change_requested',
    );
  }

  Future<void> acceptActivityTimeChange(String activityId) async {
    final doc = await _activeActivities.doc(activityId).get();
    if (!doc.exists || doc.data() == null) return;

    final data = doc.data()!;
    final activity = ActiveActivity.fromMap(data);
    final requestedTimeLabel = data['requestedTimeLabel'];
    final requestedByUserId = data['requestedByUserId'];

    if (requestedTimeLabel == null || requestedTimeLabel.toString().isEmpty) {
      return;
    }

    await _activeActivities.doc(activityId).update({
      'timeLabel': requestedTimeLabel,
      'changeRequestStatus': 'accepted',
      'updatedAt': DateTime.now().toIso8601String(),
      'requestedTimeLabel': requestedTimeLabel,
      'requestedByUserId': requestedByUserId,
    });

    final accepterName = requestedByUserId == activity.currentUserId
        ? activity.matchedUserName
        : activity.currentUserName;

    await _notificationService.createNotification(
      userId: requestedByUserId.toString(),
      title: 'Date/time accepted',
      body: '$accepterName accepted your new date/time.',
      type: 'time_change_accepted',
    );
  }

  Future<void> rejectActivityTimeChange(String activityId) async {
    final doc = await _activeActivities.doc(activityId).get();
    if (!doc.exists || doc.data() == null) return;

    final data = doc.data()!;
    final activity = ActiveActivity.fromMap(data);
    final requestedByUserId = data['requestedByUserId'];

    await _activeActivities.doc(activityId).update({
      'changeRequestStatus': 'rejected',
      'updatedAt': DateTime.now().toIso8601String(),
      'requestedTimeLabel': data['requestedTimeLabel'],
      'requestedByUserId': requestedByUserId,
    });

    final rejecterName = requestedByUserId == activity.currentUserId
        ? activity.matchedUserName
        : activity.currentUserName;

    await _notificationService.createNotification(
      userId: requestedByUserId.toString(),
      title: 'Date/time rejected',
      body: '$rejecterName rejected your date/time change.',
      type: 'time_change_rejected',
    );
  }

  Future<void> clearChangeStatus(String activityId) async {
    await _activeActivities.doc(activityId).update({
      'requestedTimeLabel': null,
      'requestedByUserId': null,
      'changeRequestStatus': null,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }
}
