import 'package:circleup/models/match_result.dart';
import 'package:circleup/models/user_presence.dart';
import 'package:circleup/services/chat_service.dart';
import 'package:circleup/services/presence_service.dart';
import 'package:circleup/services/safety_service.dart';
import 'package:circleup/state/session_controller.dart';
import 'package:circleup/theme.dart';
import 'package:circleup/widgets/app_ui.dart';
import 'package:circleup/widgets/chat_bubble.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  static const routeName = '/chat';

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();

  String roomId = '';
  String receiverId = '';
  String receiverName = 'Chat';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is MatchResult) {
      roomId = args.chatRoomId;
      receiverId = args.profile.id;
      receiverName = args.profile.name;
    } else if (args is Map) {
      roomId = args['chatRoomId']?.toString() ?? '';
      receiverId = args['matchedUserId']?.toString() ?? '';
      receiverName = args['matchedUserName']?.toString() ?? 'Chat';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _presenceLabel(UserPresence? presence) {
    if (presence == null) return 'Offline';
    if (presence.isOnline) return 'Online';

    final difference = DateTime.now().difference(presence.lastSeen);

    if (difference.inMinutes < 1) return 'Last seen just now';
    if (difference.inMinutes < 60) {
      return 'Last seen ${difference.inMinutes}m ago';
    }
    if (difference.inHours < 24) return 'Last seen ${difference.inHours}h ago';

    return 'Last seen ${difference.inDays}d ago';
  }

  Future<void> _send() async {
    final session = context.read<SessionController>();
    final currentUser = session.currentUserProfile;
    final text = _controller.text.trim();

    if (currentUser == null || text.isEmpty) return;
    if (roomId.isEmpty || receiverId.isEmpty) return;

    final safetyService = context.read<SafetyService>();
    final chatService = context.read<ChatService>();
    final messenger = ScaffoldMessenger.of(context);

    final status = await safetyService.getBlockStatus(
      currentUserId: currentUser.id,
      otherUserId: receiverId,
    );

    if (status.isBlocked) {
      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            status.iBlockedThem
                ? 'Unblock $receiverName to send a message.'
                : 'You can\'t send messages to this chat.',
          ),
        ),
      );

      return;
    }

    await chatService.sendMessage(
      roomId: roomId,
      senderId: currentUser.id,
      senderName: currentUser.name,
      receiverId: receiverId,
      receiverName: receiverName,
      text: text,
    );

    _controller.clear();
  }

  Future<void> _reportUser() async {
    final currentUser = context.read<SessionController>().currentUserProfile;
    if (currentUser == null || receiverId.isEmpty) return;

    final detailsController = TextEditingController();
    String reason = 'Inappropriate behavior';

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Report $receiverName'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: reason,
                    items: const [
                      'Inappropriate behavior',
                      'Harassment',
                      'Fake profile',
                      'Spam',
                      'Safety concern',
                      'Other',
                    ]
                        .map(
                          (item) => DropdownMenuItem(
                            value: item,
                            child: Text(item),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        reason = value ?? 'Other';
                      });
                    },
                    decoration: const InputDecoration(labelText: 'Reason'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: detailsController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Details',
                      hintText: 'Tell us what happened',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    await context.read<SafetyService>().reportUser(
                          reportedByUserId: currentUser.id,
                          reportedByUserName: currentUser.name,
                          reportedUserId: receiverId,
                          reportedUserName: receiverName,
                          reason: reason,
                          details: detailsController.text.trim(),
                        );

                    if (!dialogContext.mounted) return;
                    Navigator.pop(dialogContext);

                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Report submitted.')),
                    );
                  },
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );

    detailsController.dispose();
  }

  Future<void> _blockUser() async {
    final currentUser = context.read<SessionController>().currentUserProfile;
    if (currentUser == null || receiverId.isEmpty) return;

    final safetyService = context.read<SafetyService>();
    final messenger = ScaffoldMessenger.of(context);

    final shouldBlock = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Block $receiverName?'),
          content: Text(
            '$receiverName will no longer be able to message you. You can unblock them anytime.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Block'),
            ),
          ],
        );
      },
    );

    if (shouldBlock != true) return;

    await safetyService.blockUser(
      blockedByUserId: currentUser.id,
      blockedByUserName: currentUser.name,
      blockedUserId: receiverId,
      blockedUserName: receiverName,
    );

    if (!mounted) return;

    messenger.showSnackBar(
      SnackBar(content: Text('$receiverName blocked.')),
    );
  }

  Future<void> _unblockUser() async {
    final currentUser = context.read<SessionController>().currentUserProfile;
    if (currentUser == null || receiverId.isEmpty) return;

    final safetyService = context.read<SafetyService>();
    final messenger = ScaffoldMessenger.of(context);

    await safetyService.unblockUser(
      blockedByUserId: currentUser.id,
      blockedUserId: receiverId,
    );

    if (!mounted) return;

    messenger.showSnackBar(
      SnackBar(content: Text('$receiverName unblocked.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final currentUser = session.currentUserProfile;

    return Scaffold(
      appBar: AppBar(
        title: receiverId.isEmpty
            ? Text(receiverName)
            : StreamBuilder<UserPresence?>(
                stream:
                    context.read<PresenceService>().streamPresence(receiverId),
                builder: (context, snapshot) {
                  final presence = snapshot.data;
                  final isOnline = presence?.isOnline == true;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(receiverName),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isOnline) ...[
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            _presenceLabel(presence),
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppColors.muted,
                                ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
        actions: [
          if (receiverId.isNotEmpty && currentUser != null)
            StreamBuilder<BlockStatus>(
              stream: context.read<SafetyService>().streamBlockStatus(
                    currentUserId: currentUser.id,
                    otherUserId: receiverId,
                  ),
              builder: (context, snapshot) {
                final status = snapshot.data ??
                    const BlockStatus(
                      iBlockedThem: false,
                      theyBlockedMe: false,
                    );

                return PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'report') {
                      _reportUser();
                    } else if (value == 'block') {
                      _blockUser();
                    } else if (value == 'unblock') {
                      _unblockUser();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'report',
                      child: Text('Report user'),
                    ),
                    if (status.iBlockedThem)
                      const PopupMenuItem(
                        value: 'unblock',
                        child: Text('Unblock user'),
                      )
                    else
                      const PopupMenuItem(
                        value: 'block',
                        child: Text('Block user'),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
      body: AppGradientBackground(
        child: roomId.isEmpty || receiverId.isEmpty || currentUser == null
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child:
                      Text('Open this screen from a match to start chatting.'),
                ),
              )
            : StreamBuilder<BlockStatus>(
                stream: context.read<SafetyService>().streamBlockStatus(
                      currentUserId: currentUser.id,
                      otherUserId: receiverId,
                    ),
                builder: (context, blockedSnapshot) {
                  final status = blockedSnapshot.data ??
                      const BlockStatus(
                        iBlockedThem: false,
                        theyBlockedMe: false,
                      );

                  final inputDisabled = status.isBlocked;

                  String hintText = 'Type your message';
                  Widget? blockNotice;

                  if (status.iBlockedThem) {
                    hintText = 'You blocked this user';
                    blockNotice = Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      color: AppColors.coral.withValues(alpha: 0.12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('You blocked this user.'),
                          TextButton(
                            onPressed: _unblockUser,
                            child: const Text('Unblock'),
                          ),
                        ],
                      ),
                    );
                  } else if (status.theyBlockedMe) {
                    hintText = 'Message';
                    blockNotice = null;
                  }

                  return Column(
                    children: [
                      if (blockNotice != null) blockNotice,
                      Expanded(
                        child: StreamBuilder(
                          stream: context
                              .read<ChatService>()
                              .streamMessages(roomId),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                  child: CircularProgressIndicator());
                            }

                            final messages = snapshot.data ?? [];

                            if (messages.isEmpty) {
                              return const Center(
                                child: AccentPill(
                                  label: 'Say hi and break the ice.',
                                  icon: Icons.chat_bubble_outline_rounded,
                                  color: AppColors.cyan,
                                ),
                              );
                            }

                            return ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: messages.length,
                              itemBuilder: (context, index) {
                                final message = messages[index];

                                return ChatBubble(
                                  message: message,
                                  isMine: message.senderId == currentUser.id,
                                );
                              },
                            );
                          },
                        ),
                      ),
                      SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.line),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.ink.withValues(alpha: 0.07),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _controller,
                                    enabled: !inputDisabled,
                                    textInputAction: TextInputAction.send,
                                    onSubmitted: (_) => _send(),
                                    decoration: InputDecoration(
                                      hintText: hintText,
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 12,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton.filled(
                                  onPressed: inputDisabled ? null : _send,
                                  icon: const Icon(Icons.send_rounded),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
