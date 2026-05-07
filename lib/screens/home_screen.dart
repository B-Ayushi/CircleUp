import 'package:circleup/models/user_profile.dart';
import 'package:circleup/screens/budget_outing_screen.dart';
import 'package:circleup/screens/chat_list_screen.dart';
import 'package:circleup/screens/current_activity_screen.dart';
import 'package:circleup/screens/history_screen.dart';
import 'package:circleup/screens/login_screen.dart';
import 'package:circleup/screens/notifications_screen.dart';
import 'package:circleup/screens/profile_screen.dart';
import 'package:circleup/services/auth_service.dart';
import 'package:circleup/services/notification_service.dart';
import 'package:circleup/state/session_controller.dart';
import 'package:circleup/theme.dart';
import 'package:circleup/widgets/activity_card.dart';
import 'package:circleup/widgets/app_ui.dart';
import 'package:circleup/widgets/profile_photo_avatar.dart';
import 'package:circleup/widgets/section_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final user = session.currentUserProfile;

    final screens = [
      _buildHomeTab(context, user),
      const ChatListScreen(),
      const ProfileScreen(),
      const HistoryScreen(),
    ];

    return Scaffold(
      extendBody: true,
      appBar: _selectedIndex == 1 && user != null
          ? AppBar(
              title: const Text('Chats'),
              actions: _buildAppBarActions(context, user),
            )
          : null,
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : AppGradientBackground(child: screens[_selectedIndex]),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: NavigationBar(
            selectedIndex: _selectedIndex,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_rounded),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.chat_bubble_outline_rounded),
                selectedIcon: Icon(Icons.chat_bubble_rounded),
                label: 'Chats',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
              NavigationDestination(
                icon: Icon(Icons.history_rounded),
                selectedIcon: Icon(Icons.history_rounded),
                label: 'History',
              ),
            ],
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _buildAppBarActions(BuildContext context, UserProfile user) {
    return [
      Padding(
        padding: const EdgeInsets.only(right: 8),
        child: _NotificationAction(user: user),
      ),
      Padding(
        padding: const EdgeInsets.only(right: 12),
        child: SoftIconButton(
          tooltip: 'Log out',
          icon: Icons.logout_rounded,
          onPressed: () => _logout(context),
        ),
      ),
    ];
  }

  Future<void> _logout(BuildContext context) async {
    await context.read<AuthService>().logout();

    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      LoginScreen.routeName,
      (_) => false,
    );
  }

  Widget _buildHomeTab(BuildContext context, UserProfile? user) {
    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final firstName = user.name.split(' ').first;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ProfilePhotoAvatar(
                  name: user.name,
                  imageUrl: user.avatarUrl,
                  avatarBase64: user.avatarBase64,
                  radius: 23,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hey, $firstName',
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Ready to turn free time into a plan?',
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                _NotificationAction(user: user),
                const SizedBox(width: 8),
                SoftIconButton(
                  tooltip: 'Log out',
                  icon: Icons.logout_rounded,
                  onPressed: () => _logout(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _DiscoveryHero(
              onBudgetTap: () => Navigator.pushNamed(
                context,
                BudgetOutingScreen.routeName,
                arguments: true,
              ),
              onNoBudgetTap: () => Navigator.pushNamed(
                context,
                BudgetOutingScreen.routeName,
                arguments: false,
              ),
            ),
            const SizedBox(height: 22),
            const SectionTitle(
              title: 'Vibe buckets',
              subtitle: 'Pick the kind of hang you want today.',
            ),
            const SizedBox(height: 12),
            const _BucketStrip(),
            const SizedBox(height: 22),
            ActivityCard(
              title: 'Budget outing',
              subtitle:
                  'Set a spend limit, distance, and time. We do the matching.',
              icon: Icons.account_balance_wallet_rounded,
              accent: AppColors.blue,
              trailingLabel: 'smart',
              onTap: () => Navigator.pushNamed(
                context,
                BudgetOutingScreen.routeName,
                arguments: true,
              ),
            ),
            const SizedBox(height: 14),
            ActivityCard(
              title: 'No-budget outing',
              subtitle:
                  'Lead with interests first for spontaneous plans nearby.',
              icon: Icons.bolt_rounded,
              accent: AppColors.coral,
              trailingLabel: 'fast',
              onTap: () => Navigator.pushNamed(
                context,
                BudgetOutingScreen.routeName,
                arguments: false,
              ),
            ),
            const SizedBox(height: 22),
            SectionCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionTitle(
                    title: 'Live plans',
                    subtitle: 'Active matches, chat rooms, and timing updates.',
                    trailing: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.mint.withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.bolt_rounded,
                        color: Color(0xFF0C9B6A),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const AccentPill(
                        label: 'Requests',
                        icon: Icons.call_received_rounded,
                        color: AppColors.coral,
                      ),
                      const SizedBox(width: 8),
                      const AccentPill(
                        label: 'Chats',
                        icon: Icons.chat_bubble_rounded,
                        color: AppColors.blue,
                      ),
                      const Spacer(),
                      IconButton.filled(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          CurrentActivityScreen.routeName,
                        ),
                        icon: const Icon(Icons.arrow_forward_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationAction extends StatelessWidget {
  const _NotificationAction({required this.user});

  final UserProfile user;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: context.read<NotificationService>().streamUnreadCount(user.id),
      builder: (context, snapshot) {
        final count = snapshot.data ?? 0;

        return SoftIconButton(
          tooltip: 'Notifications',
          badgeCount: count,
          icon: Icons.notifications_none_rounded,
          onPressed: () {
            Navigator.pushNamed(
              context,
              NotificationsScreen.routeName,
            );
          },
        );
      },
    );
  }
}

class _DiscoveryHero extends StatelessWidget {
  const _DiscoveryHero({
    required this.onBudgetTap,
    required this.onNoBudgetTap,
  });

  final VoidCallback onBudgetTap;
  final VoidCallback onNoBudgetTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.violet, AppColors.blue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppColors.violet.withValues(alpha: 0.24),
            blurRadius: 32,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: const CircleUpIllustration(height: 170, compact: true),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AccentPill(
                  label: 'Nearby energy',
                  icon: Icons.radar_rounded,
                  color: AppColors.cyan,
                  foreground: Colors.white,
                ),
                const SizedBox(height: 14),
                Text(
                  'Find a circle for the plan you are actually in the mood for.',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Match by activities, budget, distance, age range, and timing in one smooth flow.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.76),
                      ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onBudgetTap,
                        icon: const Icon(Icons.wallet_rounded),
                        label: const Text('Budget'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onNoBudgetTap,
                        icon: const Icon(Icons.auto_awesome_rounded),
                        label: const Text('Vibe first'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.45),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BucketStrip extends StatelessWidget {
  const _BucketStrip();

  static const _buckets = [
    _BucketData('Coffee', Icons.local_cafe_rounded, AppColors.mango),
    _BucketData('Sport', Icons.sports_basketball_rounded, AppColors.blue),
    _BucketData('Gaming', Icons.sports_esports_rounded, AppColors.violet),
    _BucketData('Music', Icons.graphic_eq_rounded, AppColors.coral),
    _BucketData('Art', Icons.palette_rounded, AppColors.cyan),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _buckets.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final bucket = _buckets[index];

          return Container(
            width: 88,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.line),
              boxShadow: [
                BoxShadow(
                  color: bucket.color.withValues(alpha: 0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: bucket.color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(bucket.icon, color: bucket.color, size: 22),
                ),
                const SizedBox(height: 10),
                Text(
                  bucket.label,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BucketData {
  const _BucketData(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}