import 'package:circleup/screens/chat_screen.dart';
import 'package:circleup/state/session_controller.dart';
import 'package:circleup/widgets/empty_state_widget.dart';
import 'package:circleup/widgets/profile_photo_avatar.dart';
import 'package:circleup/widgets/section_card.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  static const routeName = '/chats';

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionController>().currentUserProfile;

    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('chatRooms')
          .where('participants', arrayContains: user.id)
          .snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (docs.isEmpty) {
          return const EmptyStateWidget(
            title: 'No chats yet',
            subtitle: 'Find your first match and start chatting.',
            icon: Icons.chat_bubble_outline_rounded,
          );
        }

        docs.sort((a, b) {
          final aTime = a.data()['updatedAt'];
          final bTime = b.data()['updatedAt'];

          if (aTime is Timestamp && bTime is Timestamp) {
            return bTime.compareTo(aTime);
          }

          return 0;
        });

        return ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: docs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final roomId = docs[index].id;
            final room = docs[index].data();

            final participants = List<String>.from(room['participants'] ?? []);

            final otherId = participants.firstWhere(
              (id) => id != user.id,
              orElse: () => '',
            );

            final participantNames =
                Map<String, dynamic>.from(room['participantNames'] ?? {});

            final otherName =
                participantNames[otherId]?.toString() ?? 'Unknown';

            final lastMessage =
                room['lastMessage']?.toString() ?? 'No messages yet';

            return SectionCard(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: ListTile(
                leading: ProfilePhotoAvatar(
                  name: otherName,
                  userId: otherId,
                  radius: 22,
                ),
                title: Text(
                  otherName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(
                  lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    ChatScreen.routeName,
                    arguments: {
                      'chatRoomId': roomId,
                      'matchedUserId': otherId,
                      'matchedUserName': otherName,
                    },
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}