import 'dart:convert';
import 'dart:typed_data';

import 'package:circleup/models/user_profile.dart';
import 'package:circleup/screens/login_screen.dart';
import 'package:circleup/services/auth_service.dart';
import 'package:circleup/services/presence_service.dart';
import 'package:circleup/services/profile_service.dart';
import 'package:circleup/state/session_controller.dart';
import 'package:circleup/theme.dart';
import 'package:circleup/widgets/app_ui.dart';
import 'package:circleup/widgets/profile_info_tile.dart';
import 'package:circleup/widgets/section_card.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const routeName = '/profile';

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _uploadingImage = false;

  ImageProvider? _avatarImage(UserProfile user) {
    if (user.avatarBase64 != null &&
        user.avatarBase64!.isNotEmpty) {
      try {
        final Uint8List bytes =
            base64Decode(user.avatarBase64!);

        return MemoryImage(bytes);
      } catch (_) {
        return null;
      }
    }

    if (user.avatarUrl != null &&
        user.avatarUrl!.isNotEmpty) {
      return NetworkImage(user.avatarUrl!);
    }

    return null;
  }

  Future<void> _pickAndUploadPhoto(UserProfile user) async {
    try {
      final picker = ImagePicker();

      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 35,
        maxWidth: 300,
        maxHeight: 300,
      );

      if (image == null) return;

      if (!mounted) return;

      setState(() => _uploadingImage = true);

      final profileService =
          context.read<ProfileService>();

      final session =
          context.read<SessionController>();

      final messenger =
          ScaffoldMessenger.of(context);

      final bytes = await image.readAsBytes();

      final avatarBase64 =
          await profileService.uploadProfilePhoto(
        userId: user.id,
        imageBytes: bytes,
      );

      session.updateLocalProfile(
        user.copyWith(
          avatarBase64: avatarBase64,
        ),
      );

      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Profile picture updated',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not upload image: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _uploadingImage = false);
      }
    }
  }

  Future<void> _openEditProfileSheet(
    UserProfile user,
  ) async {
    final nameController =
        TextEditingController(text: user.name);

    final ageController =
        TextEditingController(
      text: user.age.toString(),
    );

    final bioController =
        TextEditingController(text: user.bio);

    String gender = user.gender;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom:
                    MediaQuery.of(context)
                            .viewInsets
                            .bottom +
                        20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Edit Profile',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall,
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: nameController,
                      decoration:
                          const InputDecoration(
                        labelText: 'Username',
                        prefixIcon: Icon(
                          Icons.person_outline,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: gender,
                      decoration:
                          const InputDecoration(
                        labelText: 'Gender',
                        prefixIcon: Icon(
                          Icons.wc_outlined,
                        ),
                      ),
                      items: const [
                        'Woman',
                        'Man',
                        'Non-binary',
                        'Prefer not to say',
                      ]
                          .map(
                            (item) =>
                                DropdownMenuItem(
                              value: item,
                              child: Text(item),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;

                        setSheetState(() {
                          gender = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: ageController,
                      keyboardType:
                          TextInputType.number,
                      decoration:
                          const InputDecoration(
                        labelText: 'Age',
                        prefixIcon: Icon(
                          Icons.cake_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: bioController,
                      maxLines: 3,
                      decoration:
                          const InputDecoration(
                        labelText: 'Bio',
                        prefixIcon: Icon(
                          Icons.edit_note_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final name =
                              nameController.text
                                  .trim();

                          final age = int.tryParse(
                                ageController.text
                                    .trim(),
                              ) ??
                              user.age;

                          final bio =
                              bioController.text
                                  .trim();

                          if (name.isEmpty) {
                            ScaffoldMessenger.of(
                                    context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Username cannot be empty',
                                ),
                              ),
                            );

                            return;
                          }

                          final profileService =
                              context.read<
                                  ProfileService>();

                          final session =
                              context.read<
                                  SessionController>();

                          await profileService
                              .updateProfileFields(
                            userId: user.id,
                            name: name,
                            age: age,
                            gender: gender,
                            bio: bio,
                          );

                          final updatedUser =
                              user.copyWith(
                            name: name,
                            age: age,
                            gender: gender,
                            bio: bio,
                          );

                          session.updateLocalProfile(
                            updatedUser,
                          );

                          if (!context.mounted) {
                            return;
                          }

                          Navigator.pop(context);

                          ScaffoldMessenger.of(
                                  context)
                              .showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Profile updated',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.check_circle_outline,
                        ),
                        label: const Text(
                          'Save Changes',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    nameController.dispose();
    ageController.dispose();
    bioController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session =
        context.watch<SessionController>();

    final user = session.currentUserProfile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            onPressed: user == null
                ? null
                : () =>
                    _openEditProfileSheet(user),
            icon: const Icon(
              Icons.edit_outlined,
            ),
          ),
          IconButton(
            onPressed: () async {
              final session =
                  context.read<
                      SessionController>();

              final user =
                  session.currentUserProfile;

              if (user != null) {
                await context
                    .read<PresenceService>()
                    .setOffline(user.id);
              }

              await context
                  .read<AuthService>()
                  .logout();

              if (!context.mounted) return;

              Navigator
                  .pushNamedAndRemoveUntil(
                context,
                LoginScreen.routeName,
                (_) => false,
              );
            },
            icon: const Icon(
              Icons.logout_rounded,
            ),
          ),
        ],
      ),
      body: AppGradientBackground(
        child: user == null
            ? const Center(
                child:
                    CircularProgressIndicator(),
              )
            : SafeArea(
                child: Padding(
                  padding:
                      const EdgeInsets.all(20),
                  child:
                      SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding:
                              const EdgeInsets
                                  .all(20),
                          decoration:
                              BoxDecoration(
                            gradient:
                                const LinearGradient(
                              colors: [
                                AppColors.violet,
                                AppColors.blue,
                              ],
                              begin:
                                  Alignment
                                      .topLeft,
                              end: Alignment
                                  .bottomRight,
                            ),
                            borderRadius:
                                BorderRadius
                                    .circular(
                              30,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors
                                    .violet
                                    .withValues(
                                  alpha: 0.22,
                                ),
                                blurRadius: 28,
                                offset:
                                    const Offset(
                                  0,
                                  16,
                                ),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Stack(
                                children: [
                                  GestureDetector(
                                    onTap:
                                        _uploadingImage
                                            ? null
                                            : () =>
                                                _pickAndUploadPhoto(
                                                user,
                                              ),
                                    child:
                                        CircleAvatar(
                                      radius: 56,
                                      backgroundColor:
                                          AppColors
                                              .mango,
                                      backgroundImage:
                                          _avatarImage(
                                        user,
                                      ),
                                      child:
                                          _avatarImage(
                                                    user,
                                                  ) ==
                                                  null
                                              ? Text(
                                                  user.name
                                                          .isNotEmpty
                                                      ? user
                                                          .name[0]
                                                          .toUpperCase()
                                                      : '?',
                                                  style:
                                                      const TextStyle(
                                                    fontSize:
                                                        34,
                                                    fontWeight:
                                                        FontWeight.bold,
                                                    color:
                                                        Colors.white,
                                                  ),
                                                )
                                              : null,
                                    ),
                                  ),
                                  Positioned(
                                    right: 2,
                                    bottom: 2,
                                    child:
                                        CircleAvatar(
                                      radius: 19,
                                      backgroundColor:
                                          Colors
                                              .white,
                                      child:
                                          _uploadingImage
                                              ? const SizedBox(
                                                  height:
                                                      16,
                                                  width:
                                                      16,
                                                  child:
                                                      CircularProgressIndicator(
                                                    strokeWidth:
                                                        2,
                                                    color:
                                                        AppColors.violet,
                                                  ),
                                                )
                                              : const Icon(
                                                  Icons
                                                      .camera_alt_rounded,
                                                  color:
                                                      AppColors.violet,
                                                  size:
                                                      18,
                                                ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                  height: 14),
                              Text(
                                user.name,
                                textAlign:
                                    TextAlign
                                        .center,
                                style: Theme.of(
                                        context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      color: Colors
                                          .white,
                                    ),
                              ),
                              const SizedBox(
                                  height: 6),
                              Text(
                                '${user.age} | ${user.gender}',
                                style: Theme.of(
                                        context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Colors
                                          .white70,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                            height: 14),
                        Center(
                          child:
                              TextButton.icon(
                            onPressed: () =>
                                _openEditProfileSheet(
                              user,
                            ),
                            icon: const Icon(
                              Icons
                                  .edit_outlined,
                            ),
                            label: const Text(
                              'Edit Profile',
                            ),
                          ),
                        ),
                        const SizedBox(
                            height: 18),
                        SectionCard(
                          padding:
                              const EdgeInsets
                                  .all(18),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                            children: [
                              Text(
                                'Account information',
                                style: Theme.of(
                                        context)
                                    .textTheme
                                    .titleLarge,
                              ),
                              const SizedBox(
                                  height: 14),
                              ProfileInfoTile(
                                title:
                                    'Username',
                                value:
                                    user.name,
                                icon: Icons
                                    .alternate_email_rounded,
                              ),
                              const SizedBox(
                                  height: 10),
                              ProfileInfoTile(
                                title: 'Email',
                                value:
                                    user.email,
                                icon: Icons
                                    .email_outlined,
                              ),
                              const SizedBox(
                                  height: 10),
                              ProfileInfoTile(
                                title:
                                    'Gender',
                                value: user
                                    .gender,
                                icon: Icons
                                    .wc_outlined,
                              ),
                              const SizedBox(
                                  height: 10),
                              ProfileInfoTile(
                                title: 'Age',
                                value:
                                    '${user.age} years old',
                                icon: Icons
                                    .cake_outlined,
                              ),
                              const SizedBox(
                                  height: 10),
                              ProfileInfoTile(
                                title: 'Bio',
                                value: user
                                        .bio
                                        .isEmpty
                                    ? 'No bio added yet'
                                    : user.bio,
                                icon: Icons
                                    .auto_stories_outlined,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}