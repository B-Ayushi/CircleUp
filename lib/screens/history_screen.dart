import 'package:circleup/models/active_activity.dart';
import 'package:circleup/services/active_activity_service.dart';
import 'package:circleup/state/session_controller.dart';
import 'package:circleup/widgets/app_ui.dart';
import 'package:circleup/widgets/empty_state_widget.dart';
import 'package:circleup/widgets/profile_photo_avatar.dart';
import 'package:circleup/widgets/section_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  static const routeName = '/history';

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final user = session.currentUserProfile;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final activeActivityService = context.read<ActiveActivityService>();

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: AppGradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: StreamBuilder<List<ActiveActivity>>(
              stream: activeActivityService.streamCompletedActivitiesForUser(
                user.id,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final activities = snapshot.data ?? [];

                if (activities.isEmpty) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Completed Activities',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'View all activities you have completed.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 24),
                      const Expanded(
                        child: EmptyStateWidget(
                          title: 'No completed activities',
                          subtitle:
                              'You have not completed any activities yet. They will appear here once you finish them.',
                          icon: Icons.history_rounded,
                        ),
                      ),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Completed Activities',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${activities.length} completed activity',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: ListView.separated(
                        itemCount: activities.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final activity = activities[index];

                          return _HistoryCard(
                            activity: activity,
                            currentUserId: user.id,
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.activity,
    required this.currentUserId,
  });

  final ActiveActivity activity;
  final String currentUserId;

  String get otherId {
    return activity.currentUserId == currentUserId
        ? activity.matchedUserId
        : activity.currentUserId;
  }

  String get otherName {
    return activity.currentUserId == currentUserId
        ? activity.matchedUserName
        : activity.currentUserName;
  }

  String? get otherPhoto {
    return activity.currentUserId == currentUserId
        ? activity.matchedUserPhotoUrl
        : activity.currentUserPhotoUrl;
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Row(
        children: [
          ProfilePhotoAvatar(
            name: otherName,
            userId: otherId,
            imageUrl: otherPhoto,
            radius: 27,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  otherName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  activity.selectedActivities.isEmpty
                      ? 'Completed activity'
                      : activity.selectedActivities.join(', '),
                ),
                const SizedBox(height: 4),
                Text(
                  activity.timeLabel?.trim().isNotEmpty == true
                      ? activity.timeLabel!
                      : 'Date/time not selected',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle, color: Colors.green),
        ],
      ),
    );
  }
}