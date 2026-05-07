import 'package:circleup/screens/chat_screen.dart';
import 'package:circleup/screens/current_activity_screen.dart';
import 'package:circleup/screens/match_request_screen.dart';
import 'package:circleup/services/notification_service.dart';
import 'package:circleup/state/session_controller.dart';
import 'package:circleup/theme.dart';
import 'package:circleup/widgets/app_ui.dart';
import 'package:circleup/widgets/empty_state_widget.dart';
import 'package:circleup/widgets/section_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  static const routeName = '/notifications';

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final user = context.read<SessionController>().currentUserProfile;
    if (user != null) {
      context.read<NotificationService>().markAllRead(user.id);
    }
  }

  void _openNotification(BuildContext context, dynamic notification) {
    if (notification.type == 'match_request') {
      final requestId = notification.data['matchRequestId']?.toString();

      if (requestId != null && requestId.isNotEmpty) {
        Navigator.pushNamed(
          context,
          MatchRequestScreen.routeName,
          arguments: requestId,
        );
      }

      return;
    }

    if (notification.type == 'match_confirmed' ||
        notification.type == 'activity_completed' ||
        notification.type == 'time_change_requested' ||
        notification.type == 'time_change_accepted' ||
        notification.type == 'time_change_rejected') {
      Navigator.pushNamed(
        context,
        CurrentActivityScreen.routeName,
      );

      return;
    }

    if (notification.type == 'message') {
      final roomId = notification.data['chatRoomId']?.toString();
      final matchedUserId = notification.data['matchedUserId']?.toString();
      final matchedUserName = notification.data['matchedUserName']?.toString();

      if (roomId != null &&
          roomId.isNotEmpty &&
          matchedUserId != null &&
          matchedUserId.isNotEmpty) {
        Navigator.pushNamed(
          context,
          ChatScreen.routeName,
          arguments: {
            'chatRoomId': roomId,
            'matchedUserId': matchedUserId,
            'matchedUserName': matchedUserName ?? 'Chat',
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionController>().currentUserProfile;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final notificationService = context.read<NotificationService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: AppGradientBackground(
        child: StreamBuilder(
          stream: notificationService.streamNotifications(user.id),
          builder: (context, snapshot) {
            final notifications = snapshot.data ?? [];

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (notifications.isEmpty) {
              return const EmptyStateWidget(
                title: 'No notifications yet',
                subtitle:
                    'Updates about matches, chats, and requests will appear here.',
                icon: Icons.notifications_none_rounded,
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: notifications.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final notification = notifications[index];

                return SectionCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                  child: ListTile(
                    onTap: () => _openNotification(context, notification),
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: (notification.isRead
                                ? AppColors.blue
                                : AppColors.coral)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        notification.isRead
                            ? Icons.notifications_none_rounded
                            : Icons.notifications_active_rounded,
                        color: notification.isRead
                            ? AppColors.blue
                            : AppColors.coral,
                      ),
                    ),
                    title: Text(notification.title),
                    subtitle: Text(notification.body),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
