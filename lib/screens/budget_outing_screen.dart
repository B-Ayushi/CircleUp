import 'package:circleup/models/match_preferences.dart';
import 'package:circleup/models/match_result.dart';
import 'package:circleup/screens/match_screen.dart';
import 'package:circleup/services/match_preference_service.dart';
import 'package:circleup/services/match_service.dart';
import 'package:circleup/state/session_controller.dart';
import 'package:circleup/theme.dart';
import 'package:circleup/widgets/activity_chip_group.dart';
import 'package:circleup/widgets/app_ui.dart';
import 'package:circleup/widgets/primary_cta_button.dart';
import 'package:circleup/widgets/section_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BudgetOutingScreen extends StatefulWidget {
  const BudgetOutingScreen({super.key});

  static const routeName = '/outing';

  @override
  State<BudgetOutingScreen> createState() => _BudgetOutingScreenState();
}

class _BudgetOutingScreenState extends State<BudgetOutingScreen> {
  List<String> _selectedActivities = ['Cycling'];
  double _budget = 1200;
  double _distanceKm = 8;
  RangeValues _ageRange = const RangeValues(21, 32);
  String _genderPreference = 'Anyone';

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  bool _loading = false;

  static const _options = [
    'Jamming',
    'Cycling',
    'Walks',
    'Gaming',
    'Fitness',
    'Music',
    'Art',
  ];

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  String _buildTimeLabel() {
    final date = _selectedDate == null
        ? ''
        : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}';

    final time = _selectedTime == null ? '' : _selectedTime!.format(context);

    final result = '$date $time'.trim();

    return result.isEmpty ? 'Flexible' : result;
  }

  Future<void> _findMatch(bool isBudgetOuting) async {
    final session = context.read<SessionController>();
    final currentUser = session.currentUserProfile;

    if (currentUser == null) return;

    if (_selectedActivities.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one activity.')),
      );
      return;
    }

    final prefs = MatchPreferences(
      selectedActivities: _selectedActivities,
      maxBudget: isBudgetOuting ? _budget : 0,
      maxDistanceKm: _distanceKm,
      minAge: _ageRange.start.round(),
      maxAge: _ageRange.end.round(),
      genderPreference: _genderPreference,
      timeLabel: _buildTimeLabel(),
      isBudgetOuting: isBudgetOuting,
    );

    final preferenceService = context.read<MatchPreferenceService>();
    final matchService = context.read<MatchService>();
    final navigator = Navigator.of(context);

    setState(() => _loading = true);

    List<MatchResult> matches = [];

    try {
      await preferenceService.savePreferences(
        userId: currentUser.id,
        preferences: prefs,
      );

      matches = await matchService.findMatches(
        currentUser: currentUser,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not find match: $e')),
      );
    }

    if (!mounted) return;

    setState(() => _loading = false);

    navigator.pushNamed(
      MatchScreen.routeName,
      arguments: {
        'matches': matches,
        'preferences': prefs,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBudgetOuting =
        (ModalRoute.of(context)?.settings.arguments as bool?) ?? true;

    return Scaffold(
      appBar: AppBar(
        title: Text(isBudgetOuting ? 'Budget outing' : 'No-budget outing'),
      ),
      body: AppGradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PlannerHero(isBudgetOuting: isBudgetOuting),
                const SizedBox(height: 18),
                SectionCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionTitle(
                        title: 'Pick the vibe',
                        subtitle: 'Choose one or more interests for this plan.',
                      ),
                      const SizedBox(height: 14),
                      ActivityChipGroup(
                        options: _options,
                        selected: _selectedActivities,
                        onChanged: (value) =>
                            setState(() => _selectedActivities = value),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SectionCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      if (isBudgetOuting) ...[
                        _PreferenceSlider(
                          icon: Icons.account_balance_wallet_rounded,
                          label: 'Spend cap',
                          valueLabel: 'Rs ${_budget.round()}',
                          child: Slider(
                            value: _budget,
                            min: 0,
                            max: 5000,
                            divisions: 20,
                            onChanged: (value) =>
                                setState(() => _budget = value),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      _PreferenceSlider(
                        icon: Icons.near_me_rounded,
                        label: 'Distance',
                        valueLabel: '${_distanceKm.round()} km',
                        child: Slider(
                          value: _distanceKm,
                          min: 1,
                          max: 50,
                          divisions: 49,
                          onChanged: (value) =>
                              setState(() => _distanceKm = value),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _PreferenceSlider(
                        icon: Icons.people_alt_rounded,
                        label: 'Age range',
                        valueLabel:
                            '${_ageRange.start.round()}-${_ageRange.end.round()}',
                        child: RangeSlider(
                          values: _ageRange,
                          min: 18,
                          max: 60,
                          divisions: 42,
                          labels: RangeLabels(
                            '${_ageRange.start.round()}',
                            '${_ageRange.end.round()}',
                          ),
                          onChanged: (value) =>
                              setState(() => _ageRange = value),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SectionCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Match filters',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _genderPreference,
                        items: const [
                          'Anyone',
                          'Woman',
                          'Man',
                          'Non-binary',
                          'Prefer not to say',
                        ]
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text(value),
                              ),
                            )
                            .toList(),
                        onChanged: (value) => setState(
                          () => _genderPreference = value ?? 'Anyone',
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Gender preference',
                          prefixIcon: Icon(Icons.wc_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _PickerRow(
                        icon: Icons.calendar_today_rounded,
                        title: 'Date',
                        value: _selectedDate == null
                            ? 'Flexible'
                            : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                        onTap: _pickDate,
                      ),
                      const SizedBox(height: 10),
                      _PickerRow(
                        icon: Icons.access_time_rounded,
                        title: 'Time',
                        value: _selectedTime == null
                            ? 'Anytime'
                            : _selectedTime!.format(context),
                        onTap: _pickTime,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                PrimaryCtaButton(
                  label: 'Find my companion',
                  onPressed: () => _findMatch(isBudgetOuting),
                  isLoading: _loading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlannerHero extends StatelessWidget {
  const _PlannerHero({required this.isBudgetOuting});

  final bool isBudgetOuting;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isBudgetOuting
              ? const [AppColors.blue, AppColors.violet]
              : const [AppColors.coral, AppColors.mango],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: (isBudgetOuting ? AppColors.blue : AppColors.coral)
                .withValues(alpha: 0.22),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AccentPill(
                  label: isBudgetOuting ? 'Split-friendly' : 'Vibe-first',
                  icon: isBudgetOuting
                      ? Icons.savings_rounded
                      : Icons.auto_awesome_rounded,
                  color: Colors.white,
                  foreground: Colors.white,
                ),
                const SizedBox(height: 14),
                Text(
                  isBudgetOuting
                      ? 'Plan the hang without money awkwardness.'
                      : 'Let the activity lead, details can follow.',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tune your filters and CircleUp will surface people who fit.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.76),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const SizedBox(
            width: 108,
            child: CircleUpIllustration(height: 132, compact: true),
          ),
        ],
      ),
    );
  }
}

class _PreferenceSlider extends StatelessWidget {
  const _PreferenceSlider({
    required this.icon,
    required this.label,
    required this.valueLabel,
    required this.child,
  });

  final IconData icon;
  final String label;
  final String valueLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.violet.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: AppColors.violet, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child:
                  Text(label, style: Theme.of(context).textTheme.titleMedium),
            ),
            AccentPill(
              label: valueLabel,
              color: AppColors.cyan,
            ),
          ],
        ),
        child,
      ],
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cloud,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.violet),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 3),
                  Text(value, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
