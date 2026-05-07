import 'package:cloud_firestore/cloud_firestore.dart';

class UserPresence {
  UserPresence({
    required this.userId,
    required this.isOnline,
    required this.lastSeen,
  });

  final String userId;
  final bool isOnline;
  final DateTime lastSeen;

  factory UserPresence.fromMap(Map<String, dynamic> map) {
    final rawLastSeen = map['lastSeen'];

    return UserPresence(
      userId: map['userId'] as String? ?? '',
      isOnline: map['isOnline'] as bool? ?? false,
      lastSeen:
          rawLastSeen is Timestamp ? rawLastSeen.toDate() : DateTime.now(),
    );
  }
}
