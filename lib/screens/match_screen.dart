import 'package:circleup/models/match_result.dart';
import 'package:circleup/services/match_service.dart';
import 'package:circleup/state/session_controller.dart';
import 'package:circleup/widgets/app_ui.dart';
import 'package:circleup/widgets/empty_state_widget.dart';
import 'package:circleup/widgets/match_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MatchScreen extends StatefulWidget {
  const MatchScreen({super.key});

  static const routeName = '/match';

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  bool _isConfirming = false;

  List<MatchResult> _matches = [];
  int _currentIndex = 0;

  MatchResult? get _currentMatch {
    if (_matches.isEmpty || _currentIndex >= _matches.length) return null;
    return _matches[_currentIndex];
  }

  void _skipMatch() {
    if (_currentIndex < _matches.length - 1) {
      setState(() {
        _currentIndex++;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Showing next match...')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No more matches available.')),
      );
    }
  }

  Future<void> _confirmMatch(
    MatchResult match,
  ) async {
    if (_isConfirming) return;

    final session = context.read<SessionController>();
    final currentUser = session.currentUserProfile;

    if (currentUser == null) return;

    setState(() => _isConfirming = true);

    try {
      final matchService = context.read<MatchService>();
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);

      await matchService.confirmMatch(
        currentUserId: currentUser.id,
        match: match,
      );

      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(
          content:
              Text('Request sent! Waiting for the other person to go ahead.'),
        ),
      );

      navigator.pop();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error confirming match: $e')),
      );
    } finally {
      if (mounted) setState(() => _isConfirming = false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
            {};

    final matches = args['matches'] as List<MatchResult>?;

    if (matches != null && matches.isNotEmpty) {
      _matches = matches;
    }
  }

  @override
  Widget build(BuildContext context) {
    final match = _currentMatch;

    if (match == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Your match')),
        body: const AppGradientBackground(
          child: EmptyStateWidget(
            title: 'No matches found',
            subtitle:
                'Try widening your distance, budget, or activity choices.',
            icon: Icons.travel_explore_rounded,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Your match')),
      body: AppGradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Stack(
              children: [
                MatchCard(
                  match: match,
                  onChat: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Please tap Go Ahead first to start chatting.'),
                      ),
                    );
                  },
                  onSkip: () {
                    if (_isConfirming) return;
                    _skipMatch();
                  },
                  onConfirm: () {
                    if (_isConfirming) return;

                    _confirmMatch(match);
                  },
                ),
                if (_isConfirming)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.66),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
