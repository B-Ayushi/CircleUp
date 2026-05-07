// import 'package:cloud_firestore/cloud_firestore.dart';
//
// class ChatMessage {
//   ChatMessage({
//     required this.id,
//     required this.senderId,
//     required this.receiverId,
//     required this.text,
//     required this.sentAt,
//   });
//
//   final String id;
//   final String senderId;
//   final String receiverId;
//   final String text;
//   final DateTime sentAt;
//
//   Map<String, dynamic> toMap() {
//     return {
//       'id': id,
//       'senderId': senderId,
//       'receiverId': receiverId,
//       'text': text,
//       'sentAt': Timestamp.fromDate(sentAt),
//     };
//   }
//
//   factory ChatMessage.fromMap(Map<String, dynamic> map) {
//     final timestamp = map['sentAt'];
//     return ChatMessage(
//       id: map['id'] as String,
//       senderId: map['senderId'] as String,
//       receiverId: map['receiverId'] as String,
//       text: map['text'] as String,
//       sentAt: timestamp is Timestamp ? timestamp.toDate() : DateTime.now(),
//     );
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.sentAt,
    this.type = 'text', // ✅ NEW
    this.mediaUrl, // ✅ NEW
  });

  final String id;
  final String senderId;
  final String receiverId;
  final String text;
  final DateTime sentAt;

  // ✅ NEW FIELDS
  final String type; // 'text', 'audio', 'video'
  final String? mediaUrl;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'sentAt': Timestamp.fromDate(sentAt),

      // ✅ NEW
      'type': type,
      'mediaUrl': mediaUrl,
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    final timestamp = map['sentAt'];

    return ChatMessage(
      id: map['id'] as String,
      senderId: map['senderId'] as String,
      receiverId: map['receiverId'] as String,
      text: (map['text'] ?? '') as String,
      sentAt: timestamp is Timestamp ? timestamp.toDate() : DateTime.now(),

      // ✅ NEW (safe defaults for old messages)
      type: (map['type'] ?? 'text') as String,
      mediaUrl: map['mediaUrl'] as String?,
    );
  }
}
