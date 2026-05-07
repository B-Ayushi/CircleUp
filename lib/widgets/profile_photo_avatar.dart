import 'dart:convert';
import 'dart:typed_data';

import 'package:circleup/models/user_profile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ProfilePhotoAvatar extends StatelessWidget {
  const ProfilePhotoAvatar({
    super.key,
    required this.name,
    required this.radius,
    this.userId,
    this.imageUrl,
    this.avatarBase64,
  });

  final String name;
  final double radius;
  final String? userId;
  final String? imageUrl;
  final String? avatarBase64;

  @override
  Widget build(BuildContext context) {
    if (userId == null || userId!.isEmpty) {
      return _AvatarBody(
        name: name,
        radius: radius,
        imageUrl: imageUrl,
        avatarBase64: avatarBase64,
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('profiles')
          .doc(userId)
          .snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data();

        if (data == null) {
          return _AvatarBody(
            name: name,
            radius: radius,
            imageUrl: imageUrl,
            avatarBase64: avatarBase64,
          );
        }

        final profile = UserProfile.fromMap(data);

        return _AvatarBody(
          name: profile.name.isNotEmpty ? profile.name : name,
          radius: radius,
          imageUrl: profile.avatarUrl ?? imageUrl,
          avatarBase64: profile.avatarBase64 ?? avatarBase64,
        );
      },
    );
  }
}

class _AvatarBody extends StatelessWidget {
  const _AvatarBody({
    required this.name,
    required this.radius,
    this.imageUrl,
    this.avatarBase64,
  });

  final String name;
  final double radius;
  final String? imageUrl;
  final String? avatarBase64;

  ImageProvider? _imageProvider() {
    if (avatarBase64 != null && avatarBase64!.isNotEmpty) {
      try {
        final Uint8List bytes = base64Decode(avatarBase64!);
        return MemoryImage(bytes);
      } catch (_) {
        return null;
      }
    }

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return NetworkImage(imageUrl!);
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final image = _imageProvider();

    return CircleAvatar(
      radius: radius,
      backgroundImage: image,
      backgroundColor: const Color(0xFFE7E0FF),
      child: image == null
          ? Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: TextStyle(
                fontSize: radius * 0.75,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF5B4AE8),
              ),
            )
          : null,
    );
  }
}