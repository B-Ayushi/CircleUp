import 'dart:async';

import 'package:circleup/models/active_activity.dart';
import 'package:circleup/models/user_profile.dart';
import 'package:circleup/services/active_activity_service.dart';
import 'package:circleup/services/auth_service.dart';
import 'package:circleup/services/presence_service.dart';
import 'package:circleup/services/profile_service.dart';
import 'package:flutter/widgets.dart';

class SessionController extends ChangeNotifier with WidgetsBindingObserver {
  AuthService? _authService;
  ProfileService? _profileService;
  ActiveActivityService? _activeActivityService;
  PresenceService? _presenceService;

  StreamSubscription? _authSubscription;
  StreamSubscription? _activitySubscription;

  UserProfile? currentUserProfile;
  ActiveActivity? activeActivity;
  bool isLoading = true;

  bool _isObserverAdded = false;

  void bind(
    AuthService authService,
    ProfileService profileService,
    ActiveActivityService activeActivityService,
    PresenceService presenceService,
  ) {
    if (_authService == authService &&
        _profileService == profileService &&
        _activeActivityService == activeActivityService &&
        _presenceService == presenceService) {
      return;
    }

    _authService = authService;
    _profileService = profileService;
    _activeActivityService = activeActivityService;
    _presenceService = presenceService;

    if (!_isObserverAdded) {
      WidgetsBinding.instance.addObserver(this);
      _isObserverAdded = true;
    }

    _authSubscription?.cancel();
    _activitySubscription?.cancel();

    _authSubscription = authService.authStateChanges.listen((user) async {
      isLoading = true;
      notifyListeners();

      if (user == null) {
        final oldUserId = currentUserProfile?.id;
        if (oldUserId != null) {
          await _presenceService?.setOffline(oldUserId);
        }

        currentUserProfile = null;
        activeActivity = null;
      } else {
        currentUserProfile = await profileService.fetchProfile(user.uid);

        await _presenceService?.setOnline(user.uid);

        _subscribeToActiveActivity(user.uid);
      }

      isLoading = false;
      notifyListeners();
    });
  }

  Future<void> refreshProfile() async {
    final user = _authService?.currentUser;
    if (user == null || _profileService == null) return;

    currentUserProfile = await _profileService!.fetchProfile(user.uid);
    notifyListeners();
  }

  void updateLocalProfile(UserProfile profile) {
    currentUserProfile = profile;
    notifyListeners();
  }

  void _subscribeToActiveActivity(String userId) {
    _activitySubscription?.cancel();

    _activitySubscription = _activeActivityService!
        .streamActiveActivityForUser(userId)
        .listen((activity) {
      activeActivity = activity;
      notifyListeners();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final userId = _authService?.currentUser?.uid;

    if (userId == null || _presenceService == null) return;

    if (state == AppLifecycleState.resumed) {
      _presenceService!.setOnline(userId);
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.inactive) {
      _presenceService!.setOffline(userId);
    }
  }

  bool get isLoggedIn => currentUserProfile != null;

  @override
  void dispose() {
    final userId = _authService?.currentUser?.uid;

    if (userId != null) {
      _presenceService?.setOffline(userId);
    }

    if (_isObserverAdded) {
      WidgetsBinding.instance.removeObserver(this);
    }

    _authSubscription?.cancel();
    _activitySubscription?.cancel();

    super.dispose();
  }
}
