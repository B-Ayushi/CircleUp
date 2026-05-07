import 'dart:math';

import 'package:circleup/models/match_preferences.dart';
import 'package:circleup/models/match_result.dart';
import 'package:circleup/models/user_profile.dart';

import 'package:circleup/services/active_activity_service.dart';
import 'package:circleup/services/match_preference_service.dart';
import 'package:circleup/services/match_request_service.dart';
import 'package:circleup/services/profile_service.dart';

class MatchService {
  MatchService(
    this._profileService,
    ActiveActivityService _,
    this._matchPreferenceService,
    this._matchRequestService,
  );

  final ProfileService _profileService;
  final MatchPreferenceService _matchPreferenceService;
  final MatchRequestService _matchRequestService;

  Future<List<MatchResult>> findMatches({
    required UserProfile currentUser,
  }) async {
    final currentPrefs =
        await _matchPreferenceService.fetchPreferences(currentUser.id);

    if (currentPrefs == null) {
      return [];
    }

    final otherProfiles =
        await _profileService.fetchAllOtherProfiles(currentUser.id);

    final otherPrefsMap =
        await _matchPreferenceService.fetchAllPreferencesExcept(
      currentUser.id,
    );

    final results = <MatchResult>[];

    for (final profile in otherProfiles) {
      final otherPrefs = otherPrefsMap[profile.id];

      if (otherPrefs == null) {
        continue;
      }

      if (!_passesBasicFilters(
        currentPrefs: currentPrefs,
        otherProfile: profile,
      )) {
        continue;
      }

      final sharedActivities = otherPrefs.selectedActivities
          .where(
            (activity) => currentPrefs.selectedActivities.contains(activity),
          )
          .toList();

      if (sharedActivities.isEmpty) {
        continue;
      }

      if (!_budgetCompatible(currentPrefs, otherPrefs)) {
        continue;
      }

      final score = _score(
        currentUser: currentUser,
        candidate: profile,
        currentPrefs: currentPrefs,
        otherPrefs: otherPrefs,
        sharedActivities: sharedActivities,
      );

      results.add(
        MatchResult(
          profile: profile,
          compatibility: score,
          sharedTags: sharedActivities.take(3).toList(),
          chatRoomId: _buildRoomId(
            currentUser.id,
            profile.id,
          ),
        ),
      );
    }

    results.sort(
      (a, b) => b.compatibility.compareTo(a.compatibility),
    );

    return results;
  }

  Future<MatchResult?> findBestMatch({
    required UserProfile currentUser,
  }) async {
    final matches = await findMatches(
      currentUser: currentUser,
    );

    if (matches.isEmpty) {
      return null;
    }

    return matches.first;
  }

  bool _passesBasicFilters({
    required MatchPreferences currentPrefs,
    required UserProfile otherProfile,
  }) {
    final withinAge = otherProfile.age >= currentPrefs.minAge &&
        otherProfile.age <= currentPrefs.maxAge;

    final genderOk = currentPrefs.genderPreference == 'Anyone' ||
        otherProfile.gender.toLowerCase() ==
            currentPrefs.genderPreference.toLowerCase();

    return withinAge && genderOk;
  }

  bool _budgetCompatible(
    MatchPreferences currentPrefs,
    MatchPreferences otherPrefs,
  ) {
    if (!currentPrefs.isBudgetOuting && !otherPrefs.isBudgetOuting) {
      return true;
    }

    if (currentPrefs.isBudgetOuting && otherPrefs.isBudgetOuting) {
      final gap = (currentPrefs.maxBudget - otherPrefs.maxBudget).abs();

      return gap <= 1000;
    }

    return true;
  }

  int _score({
    required UserProfile currentUser,
    required UserProfile candidate,
    required MatchPreferences currentPrefs,
    required MatchPreferences otherPrefs,
    required List<String> sharedActivities,
  }) {
    final ageGap = (candidate.age - currentUser.age).abs();

    final budgetGap = currentPrefs.isBudgetOuting && otherPrefs.isBudgetOuting
        ? (candidateBudgetSafe(otherPrefs) - candidateBudgetSafe(currentPrefs))
            .abs()
        : 0;

    final activityScore = sharedActivities.length * 12;

    final agePenalty = ageGap;

    final budgetPenalty = budgetGap ~/ 300;

    final raw = 70 + activityScore - agePenalty - budgetPenalty;

    return min(
      99,
      max(45, raw),
    );
  }

  double candidateBudgetSafe(
    MatchPreferences prefs,
  ) {
    return prefs.maxBudget;
  }

  Future<void> confirmMatch({
    required String currentUserId,
    required MatchResult match,
  }) async {
    final currentUser = await _profileService.fetchProfile(
      currentUserId,
    );

    if (currentUser == null) {
      return;
    }

    final preferences = await _matchPreferenceService.fetchPreferences(
      currentUserId,
    );

    if (preferences == null) {
      return;
    }

    await _matchRequestService.createMatchRequest(
      requesterId: currentUser.id,
      requesterName: currentUser.name,
      receiverId: match.profile.id,
      receiverName: match.profile.name,
      compatibility: match.compatibility,
      selectedActivities: preferences.selectedActivities,
      timeLabel: preferences.timeLabel,
      isBudgetOuting: preferences.isBudgetOuting,
      maxBudget: preferences.maxBudget,
    );
  }

  String _buildRoomId(
    String a,
    String b,
  ) {
    final ids = [a, b]..sort();

    return ids.join('_');
  }
}
