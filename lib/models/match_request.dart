import 'package:cloud_firestore/cloud_firestore.dart';

class MatchRequest {
  MatchRequest({
    required this.id,
    required this.requesterId,
    required this.requesterName,
    required this.receiverId,
    required this.receiverName,
    required this.compatibility,
    required this.selectedActivities,
    required this.timeLabel,
    required this.isBudgetOuting,
    required this.maxBudget,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String requesterId;
  final String requesterName;
  final String receiverId;
  final String receiverName;
  final int compatibility;
  final List<String> selectedActivities;
  final String timeLabel;
  final bool isBudgetOuting;
  final double maxBudget;
  final String status;
  final DateTime createdAt;

  factory MatchRequest.fromMap(Map<String, dynamic> map) {
    final rawDate = map['createdAt'];

    return MatchRequest(
      id: map['id'] as String? ?? '',
      requesterId: map['requesterId'] as String? ?? '',
      requesterName: map['requesterName'] as String? ?? '',
      receiverId: map['receiverId'] as String? ?? '',
      receiverName: map['receiverName'] as String? ?? '',
      compatibility: (map['compatibility'] as num?)?.toInt() ?? 0,
      selectedActivities:
          List<String>.from(map['selectedActivities'] as List? ?? []),
      timeLabel: map['timeLabel'] as String? ?? '',
      isBudgetOuting: map['isBudgetOuting'] as bool? ?? true,
      maxBudget: (map['maxBudget'] as num?)?.toDouble() ?? 0,
      status: map['status'] as String? ?? 'pending',
      createdAt: rawDate is Timestamp ? rawDate.toDate() : DateTime.now(),
    );
  }
}
