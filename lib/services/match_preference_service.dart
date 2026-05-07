import 'package:circleup/models/match_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MatchPreferenceService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _preferences =>
      _firestore.collection('matchPreferences');

  Future<void> savePreferences({
    required String userId,
    required MatchPreferences preferences,
  }) async {
    await _preferences.doc(userId).set({
      'userId': userId,
      'selectedActivities': preferences.selectedActivities,
      'maxBudget': preferences.maxBudget,
      'maxDistanceKm': preferences.maxDistanceKm,
      'minAge': preferences.minAge,
      'maxAge': preferences.maxAge,
      'genderPreference': preferences.genderPreference,
      'timeLabel': preferences.timeLabel,
      'isBudgetOuting': preferences.isBudgetOuting,
      'updatedAt': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));
  }

  Future<MatchPreferences?> fetchPreferences(String userId) async {
    final doc = await _preferences.doc(userId).get();

    if (!doc.exists || doc.data() == null) return null;

    final data = doc.data()!;

    return MatchPreferences(
      selectedActivities:
          List<String>.from(data['selectedActivities'] as List? ?? []),
      maxBudget: (data['maxBudget'] as num?)?.toDouble() ?? 0,
      maxDistanceKm: (data['maxDistanceKm'] as num?)?.toDouble() ?? 50,
      minAge: (data['minAge'] as num?)?.toInt() ?? 18,
      maxAge: (data['maxAge'] as num?)?.toInt() ?? 60,
      genderPreference: data['genderPreference'] as String? ?? 'Anyone',
      timeLabel: data['timeLabel'] as String? ?? '',
      isBudgetOuting: data['isBudgetOuting'] as bool? ?? true,
    );
  }

  Future<Map<String, MatchPreferences>> fetchAllPreferencesExcept(
    String currentUserId,
  ) async {
    final snapshot = await _preferences.get();

    final result = <String, MatchPreferences>{};

    for (final doc in snapshot.docs) {
      if (doc.id == currentUserId) continue;

      final data = doc.data();

      result[doc.id] = MatchPreferences(
        selectedActivities:
            List<String>.from(data['selectedActivities'] as List? ?? []),
        maxBudget: (data['maxBudget'] as num?)?.toDouble() ?? 0,
        maxDistanceKm: (data['maxDistanceKm'] as num?)?.toDouble() ?? 50,
        minAge: (data['minAge'] as num?)?.toInt() ?? 18,
        maxAge: (data['maxAge'] as num?)?.toInt() ?? 60,
        genderPreference: data['genderPreference'] as String? ?? 'Anyone',
        timeLabel: data['timeLabel'] as String? ?? '',
        isBudgetOuting: data['isBudgetOuting'] as bool? ?? true,
      );
    }

    return result;
  }
}
