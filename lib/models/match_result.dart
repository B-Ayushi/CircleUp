import 'package:circleup/models/user_profile.dart';

class MatchResult {
  MatchResult({
    required this.profile,
    required this.compatibility,
    required this.sharedTags,
    required this.chatRoomId,
  });

  final UserProfile profile;
  final int compatibility;
  final List<String> sharedTags;
  final String chatRoomId;
}
