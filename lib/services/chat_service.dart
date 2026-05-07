import 'package:circleup/models/chat_message.dart';
import 'package:circleup/services/notification_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class ChatService {
  ChatService(this._notificationService);

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService;
  final Uuid _uuid = const Uuid();

  CollectionReference<Map<String, dynamic>> _messagesRef(String roomId) {
    return _firestore
        .collection('chatRooms')
        .doc(roomId)
        .collection('messages');
  }

  Stream<List<ChatMessage>> streamMessages(String roomId) {
    return _messagesRef(roomId)
        .orderBy('sentAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ChatMessage.fromMap(doc.data()))
              .toList(),
        );
  }

  Future<void> sendMessage({
    required String roomId,
    required String senderId,
    required String senderName,
    required String receiverId,
    required String receiverName,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final message = ChatMessage(
      id: _uuid.v4(),
      senderId: senderId,
      receiverId: receiverId,
      text: trimmed,
      sentAt: DateTime.now(),
      type: 'text',
    );

    final batch = _firestore.batch();

    final roomRef = _firestore.collection('chatRooms').doc(roomId);
    final messageRef = _messagesRef(roomId).doc(message.id);

    batch.set(
      roomRef,
      {
        'participants': [senderId, receiverId],
        'participantNames': {
          senderId: senderName,
          receiverId: receiverName,
        },
        'lastMessage': trimmed,
        'lastMessageSenderId': senderId,
        'updatedAt': Timestamp.fromDate(message.sentAt),
      },
      SetOptions(merge: true),
    );

    batch.set(messageRef, message.toMap());

    await batch.commit();

    await _notificationService.createNotification(
      userId: receiverId,
      title: 'New message from $senderName',
      body: trimmed,
      type: 'message',
    );
  }
}
