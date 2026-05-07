import 'package:circleup/screens/budget_outing_screen.dart';
import 'package:circleup/screens/chat_list_screen.dart';
import 'package:circleup/screens/chat_screen.dart';
import 'package:circleup/screens/current_activity_screen.dart';
import 'package:circleup/screens/history_screen.dart';
import 'package:circleup/screens/home_screen.dart';
import 'package:circleup/screens/login_screen.dart';
import 'package:circleup/screens/match_request_screen.dart';
import 'package:circleup/screens/match_screen.dart';
import 'package:circleup/screens/notifications_screen.dart';
import 'package:circleup/screens/profile_screen.dart';
import 'package:circleup/screens/signup_screen.dart';
import 'package:circleup/screens/splash_screen.dart';

import 'package:circleup/services/active_activity_service.dart';
import 'package:circleup/services/auth_service.dart';
import 'package:circleup/services/chat_service.dart';
import 'package:circleup/services/match_preference_service.dart';
import 'package:circleup/services/match_request_service.dart';
import 'package:circleup/services/match_service.dart';
import 'package:circleup/services/notification_service.dart';
import 'package:circleup/services/profile_service.dart';
import 'package:circleup/services/presence_service.dart';
import 'package:circleup/state/session_controller.dart';
import 'package:circleup/state/signup_controller.dart';
import 'package:circleup/theme.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:circleup/services/safety_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const CircleUpApp());
}

class CircleUpApp extends StatelessWidget {
  const CircleUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),
        Provider<ProfileService>(
          create: (_) => ProfileService(),
        ),
        Provider<NotificationService>(
          create: (_) => NotificationService(),
        ),
        Provider<PresenceService>(
          create: (_) => PresenceService(),
        ),
        Provider<SafetyService>(
          create: (_) => SafetyService(),
        ),
        ProxyProvider<NotificationService, ChatService>(
          update: (_, notificationService, __) {
            return ChatService(notificationService);
          },
        ),
        ProxyProvider<NotificationService, ActiveActivityService>(
          update: (_, notificationService, __) {
            return ActiveActivityService(notificationService);
          },
        ),
        ProxyProvider2<ActiveActivityService, NotificationService,
            MatchRequestService>(
          update: (_, activeActivityService, notificationService, __) {
            return MatchRequestService(
              activeActivityService,
              notificationService,
            );
          },
        ),
        Provider<MatchPreferenceService>(
          create: (_) => MatchPreferenceService(),
        ),
        ProxyProvider4<ProfileService, ActiveActivityService,
            MatchPreferenceService, MatchRequestService, MatchService>(
          update: (
            _,
            profileService,
            activeActivityService,
            matchPreferenceService,
            matchRequestService,
            __,
          ) {
            return MatchService(
              profileService,
              activeActivityService,
              matchPreferenceService,
              matchRequestService,
            );
          },
        ),
        ChangeNotifierProvider<SignupController>(
          create: (_) => SignupController(),
        ),
        ChangeNotifierProxyProvider4<AuthService, ProfileService,
            ActiveActivityService, PresenceService, SessionController>(
          create: (_) => SessionController(),
          update: (
            _,
            authService,
            profileService,
            activeActivityService,
            presenceService,
            session,
          ) {
            final controller = session ?? SessionController();

            controller.bind(
              authService,
              profileService,
              activeActivityService,
              presenceService,
            );

            return controller;
          },
        ),
      ],
      child: MaterialApp(
        title: 'CircleUp',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        initialRoute: SplashScreen.routeName,
        routes: {
          SplashScreen.routeName: (_) => const SplashScreen(),
          LoginScreen.routeName: (_) => const LoginScreen(),
          SignupScreen.routeName: (_) => const SignupScreen(),
          HomeScreen.routeName: (_) => const HomeScreen(),
          CurrentActivityScreen.routeName: (_) => const CurrentActivityScreen(),
          ProfileScreen.routeName: (_) => const ProfileScreen(),
          HistoryScreen.routeName: (_) => const HistoryScreen(),
          BudgetOutingScreen.routeName: (_) => const BudgetOutingScreen(),
          MatchScreen.routeName: (_) => const MatchScreen(),
          MatchRequestScreen.routeName: (_) => const MatchRequestScreen(),
          ChatScreen.routeName: (_) => const ChatScreen(),
          NotificationsScreen.routeName: (_) => const NotificationsScreen(),
          ChatListScreen.routeName: (_) => const ChatListScreen(),
        },
      ),
    );
  }
}
