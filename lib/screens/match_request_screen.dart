import 'package:circleup/services/match_request_service.dart';
import 'package:circleup/state/session_controller.dart';
import 'package:circleup/theme.dart';
import 'package:circleup/widgets/app_ui.dart';
import 'package:circleup/widgets/section_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MatchRequestScreen extends StatelessWidget {
  const MatchRequestScreen({super.key});

  static const routeName = '/match-request';

  @override
  Widget build(BuildContext context) {
    final requestId =
        ModalRoute.of(context)?.settings.arguments?.toString() ?? '';

    final user = context.watch<SessionController>().currentUserProfile;

    if (requestId.isEmpty || user == null) {
      return const Scaffold(
        body: Center(child: Text('Invalid match request')),
      );
    }

    final service = context.read<MatchRequestService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Match request')),
      body: AppGradientBackground(
        child: StreamBuilder(
          stream: service.streamRequest(requestId),
          builder: (context, snapshot) {
            final request = snapshot.data;

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (request == null) {
              return const Center(child: Text('Request not found'));
            }

            final isReceiver = user.id == request.receiverId;

            return Padding(
              padding: const EdgeInsets.all(20),
              child: SectionCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        UserAvatar(name: request.requesterName, radius: 28),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            '${request.requesterName} wants to match with you',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AccentPill(
                      label: '${request.compatibility}% compatible',
                      icon: Icons.auto_awesome_rounded,
                      color: AppColors.coral,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Activities: ${request.selectedActivities.join(', ')}',
                    ),
                    const SizedBox(height: 8),
                    Text('Time: ${request.timeLabel}'),
                    const SizedBox(height: 8),
                    Text(
                      request.isBudgetOuting
                          ? 'Budget: Rs ${request.maxBudget.round()}'
                          : 'No-budget outing',
                    ),
                    const SizedBox(height: 20),
                    if (request.status != 'pending')
                      Text('Status: ${request.status}')
                    else if (!isReceiver)
                      const Text('Waiting for the other person to respond.')
                    else
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                await service.rejectRequest(request.id);
                                if (!context.mounted) return;
                                Navigator.pop(context);
                              },
                              icon: const Icon(Icons.close_rounded),
                              label: const Text('Reject'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                await service.acceptRequest(request.id);
                                if (!context.mounted) return;
                                Navigator.pop(context);
                              },
                              icon: const Icon(Icons.check_rounded),
                              label: const Text('Go ahead'),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
