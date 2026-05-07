class ActiveActivity {
  ActiveActivity({
    required this.id,
    required this.currentUserId,
    required this.matchedUserId,
    required this.currentUserName,
    required this.currentUserPhotoUrl,
    required this.matchedUserName,
    required this.matchedUserPhotoUrl,
    required this.selectedActivities,
    required this.budgetMode,
    required this.maxBudget,
    required this.compatibilityPercentage,
    required this.status,
    required this.createdAt,
    this.timeLabel,
    this.participants = const [],
    this.requestedTimeLabel,
    this.requestedByUserId,
    this.changeRequestStatus,
  });

  final String id;
  final String currentUserId;
  final String matchedUserId;

  final String currentUserName;
  final String? currentUserPhotoUrl;

  final String matchedUserName;
  final String? matchedUserPhotoUrl;

  final List<String> selectedActivities;
  final bool budgetMode;
  final double maxBudget;
  final int compatibilityPercentage;
  final String status;
  final DateTime createdAt;
  final String? timeLabel;

  final List<String> participants;

  final String? requestedTimeLabel;
  final String? requestedByUserId;
  final String? changeRequestStatus;

  bool get hasPendingChangeRequest => changeRequestStatus == 'pending';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'currentUserId': currentUserId,
      'matchedUserId': matchedUserId,
      'currentUserName': currentUserName,
      'currentUserPhotoUrl': currentUserPhotoUrl,
      'matchedUserName': matchedUserName,
      'matchedUserPhotoUrl': matchedUserPhotoUrl,
      'selectedActivities': selectedActivities,
      'budgetMode': budgetMode,
      'maxBudget': maxBudget,
      'compatibilityPercentage': compatibilityPercentage,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'timeLabel': timeLabel,
      'participants': participants.isNotEmpty
          ? participants
          : [currentUserId, matchedUserId],
      'requestedTimeLabel': requestedTimeLabel,
      'requestedByUserId': requestedByUserId,
      'changeRequestStatus': changeRequestStatus,
    };
  }

  factory ActiveActivity.fromMap(Map<String, dynamic> map) {
    return ActiveActivity(
      id: map['id'] as String? ?? '',
      currentUserId: map['currentUserId'] as String? ?? '',
      matchedUserId: map['matchedUserId'] as String? ?? '',
      currentUserName: map['currentUserName'] as String? ?? '',
      currentUserPhotoUrl: map['currentUserPhotoUrl'] as String?,
      matchedUserName: map['matchedUserName'] as String? ?? 'Unknown',
      matchedUserPhotoUrl: map['matchedUserPhotoUrl'] as String?,
      selectedActivities:
          List<String>.from(map['selectedActivities'] as List? ?? []),
      budgetMode: map['budgetMode'] as bool? ?? true,
      maxBudget: (map['maxBudget'] as num?)?.toDouble() ?? 0,
      compatibilityPercentage:
          (map['compatibilityPercentage'] as num?)?.toInt() ?? 0,
      status: map['status'] as String? ?? 'active',
      createdAt: _parseDate(map['createdAt']),
      timeLabel: map['timeLabel'] as String?,
      participants: List<String>.from(map['participants'] as List? ?? []),
      requestedTimeLabel: map['requestedTimeLabel'] as String?,
      requestedByUserId: map['requestedByUserId'] as String?,
      changeRequestStatus: map['changeRequestStatus'] as String?,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }
}
