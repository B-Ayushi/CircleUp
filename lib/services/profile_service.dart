import 'dart:convert';
import 'dart:typed_data';

import 'package:circleup/models/user_profile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _profiles =>
      _firestore.collection('profiles');

  Future<void> createOrUpdateProfile(UserProfile profile) async {
    await _profiles.doc(profile.id).set(
          profile.toMap(),
          SetOptions(merge: true),
        );
  }

  Future<UserProfile?> fetchProfile(String uid) async {
    final doc = await _profiles.doc(uid).get();

    if (!doc.exists || doc.data() == null) return null;

    return UserProfile.fromMap(doc.data()!);
  }

  Future<List<UserProfile>> fetchAllOtherProfiles(String currentUserId) async {
    final snapshot = await _profiles.get();

    return snapshot.docs
        .where((doc) => doc.id != currentUserId)
        .map((doc) => UserProfile.fromMap(doc.data()))
        .toList();
  }

  Future<String> uploadProfilePhoto({
    required String userId,
    required Uint8List imageBytes,
  }) async {
    final base64Image = base64Encode(imageBytes);

    await _profiles.doc(userId).set(
      {
        'avatarBase64': base64Image,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      SetOptions(merge: true),
    );

    return base64Image;
  }

  Future<void> updateProfileFields({
    required String userId,
    required String name,
    required int age,
    required String gender,
    required String bio,
  }) async {
    await _profiles.doc(userId).set(
      {
        'name': name,
        'age': age,
        'gender': gender,
        'bio': bio,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      SetOptions(merge: true),
    );
  }
}