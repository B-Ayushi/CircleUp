import 'package:circleup/models/active_activity.dart';
import 'package:circleup/screens/chat_screen.dart';
import 'package:circleup/services/active_activity_service.dart';
import 'package:circleup/state/session_controller.dart';
import 'package:circleup/theme.dart';
import 'package:circleup/widgets/app_ui.dart';
import 'package:circleup/widgets/empty_state_widget.dart';
import 'package:circleup/widgets/section_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CurrentActivityScreen extends StatelessWidget {
  const CurrentActivityScreen({super.key});

  static const routeName = '/current-activity';

  Future<void> _requestDateTimeChange({
    required BuildContext context,
    required ActiveActivity activity,
    required String currentUserId,
  }) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (pickedDate == null || !context.mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime == null || !context.mounted) return;

    final newTimeLabel =
        '${pickedDate.day}/${pickedDate.month}/${pickedDate.year} ${pickedTime.format(context)}';

    await context.read<ActiveActivityService>().requestActivityTimeChange(
          activityId: activity.id,
          requestedByUserId: currentUserId,
          newTimeLabel: newTimeLabel,
        );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Change request sent. Waiting for the other person.'),
      ),
    );
  }

  Future<void> _acceptChange({
    required BuildContext context,
    required ActiveActivity activity,
  }) async {
    await context.read<ActiveActivityService>().acceptActivityTimeChange(
          activity.id,
        );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Date/time change accepted.')),
    );
  }

  Future<void> _rejectChange({
    required BuildContext context,
    required ActiveActivity activity,
  }) async {
    await context.read<ActiveActivityService>().rejectActivityTimeChange(
          activity.id,
        );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Date/time change rejected.')),
    );
  }

  Future<void> _clearStatus({
    required BuildContext context,
    required ActiveActivity activity,
  }) async {
    await context.read<ActiveActivityService>().clearChangeStatus(activity.id);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionController>().currentUserProfile;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final activityService = context.read<ActiveActivityService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Current Activities')),
      body: AppGradientBackground(
        child: StreamBuilder<List<ActiveActivity>>(
          stream: activityService.streamAllActiveActivitiesForUser(user.id),
          builder: (context, snapshot) {
            final activities = snapshot.data ?? [];

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (activities.isEmpty) {
              return const EmptyStateWidget(
                title: 'No active activities',
                subtitle: 'Your ongoing matches will appear here.',
                icon: Icons.groups_rounded,
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: activities.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final activity = activities[index];

                final isCreator = activity.currentUserId == user.id;
                final otherUserId =
                    isCreator ? activity.matchedUserId : activity.currentUserId;
                final otherUserName = isCreator
                    ? activity.matchedUserName
                    : activity.currentUserName;
                final otherPhoto = isCreator
                    ? activity.matchedUserPhotoUrl
                    : activity.currentUserPhotoUrl;

                final hasPending = activity.changeRequestStatus == 'pending';
                final requestByMe = activity.requestedByUserId == user.id;
                final requestByOther = hasPending &&
                    activity.requestedByUserId != null &&
                    !requestByMe;

                final statusAccepted =
                    activity.changeRequestStatus == 'accepted' && requestByMe;
                final statusRejected =
                    activity.changeRequestStatus == 'rejected' && requestByMe;

                return SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          UserAvatar(
                            name: otherUserName,
                            imageUrl: otherPhoto,
                            radius: 27,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  otherUserName,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${activity.compatibilityPercentage}% compatibility',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: activity.selectedActivities
                            .map((e) => Chip(label: Text(e)))
                            .toList(),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.schedule_rounded, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              activity.timeLabel?.trim().isNotEmpty == true
                                  ? activity.timeLabel!
                                  : 'Date/time not selected',
                            ),
                          ),
                        ],
                      ),
                      if (hasPending) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.mango.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            requestByMe
                                ? 'Waiting for $otherUserName to accept your new date/time: ${activity.requestedTimeLabel}'
                                : '$otherUserName requested a new date/time: ${activity.requestedTimeLabel}',
                          ),
                        ),
                      ],
                      if (statusAccepted || statusRejected) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: statusAccepted
                                ? AppColors.mint.withValues(alpha: 0.18)
                                : AppColors.coral.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  statusAccepted
                                      ? '$otherUserName accepted your date/time change.'
                                      : '$otherUserName rejected your date/time change. Please modify preferences and try again.',
                                ),
                              ),
                              TextButton(
                                onPressed: () => _clearStatus(
                                  context: context,
                                  activity: activity,
                                ),
                                child: const Text('OK'),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      if (requestByOther)
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _rejectChange(
                                  context: context,
                                  activity: activity,
                                ),
                                icon: const Icon(Icons.close_rounded),
                                label: const Text('Reject'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _acceptChange(
                                  context: context,
                                  activity: activity,
                                ),
                                icon: const Icon(Icons.check_rounded),
                                label: const Text('Accept'),
                              ),
                            ),
                          ],
                        ),
                      if (requestByOther) const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  ChatScreen.routeName,
                                  arguments: {
                                    'chatRoomId': activity.id,
                                    'matchedUserId': otherUserId,
                                    'matchedUserName': otherUserName,
                                  },
                                );
                              },
                              icon: const Icon(Icons.chat_bubble_rounded),
                              label: const Text('Chat'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                await activityService
                                    .completeActivity(activity.id);

                                if (!context.mounted) return;

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Activity completed!'),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.check_circle_rounded),
                              label: const Text('Complete'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton.icon(
                          onPressed: hasPending
                              ? null
                              : () => _requestDateTimeChange(
                                    context: context,
                                    activity: activity,
                                    currentUserId: user.id,
                                  ),
                          icon: const Icon(Icons.edit_calendar_rounded),
                          label: const Text('Change Date / Time'),
                        ),
                      ),
                    ],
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
