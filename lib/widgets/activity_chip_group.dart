import 'package:circleup/theme.dart';
import 'package:flutter/material.dart';

class ActivityChipGroup extends StatelessWidget {
  const ActivityChipGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<String> options;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: options.map((option) {
        final isSelected = selected.contains(option);
        return FilterChip(
          avatar: Icon(
            _iconFor(option),
            size: 17,
            color: isSelected ? Colors.white : _colorFor(option),
          ),
          label: Text(option),
          selected: isSelected,
          showCheckmark: false,
          selectedColor: _colorFor(option),
          backgroundColor: Colors.white,
          side: BorderSide(
            color: isSelected ? _colorFor(option) : AppColors.line,
          ),
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : AppColors.ink,
            fontWeight: FontWeight.w800,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          onSelected: (value) {
            final updated = [...selected];
            if (value) {
              updated.add(option);
            } else {
              updated.remove(option);
            }
            onChanged(updated);
          },
        );
      }).toList(),
    );
  }

  IconData _iconFor(String option) {
    switch (option.toLowerCase()) {
      case 'jamming':
      case 'music':
        return Icons.graphic_eq_rounded;
      case 'cycling':
        return Icons.directions_bike_rounded;
      case 'walks':
        return Icons.directions_walk_rounded;
      case 'gaming':
        return Icons.sports_esports_rounded;
      case 'fitness':
        return Icons.fitness_center_rounded;
      case 'art':
        return Icons.palette_rounded;
      default:
        return Icons.auto_awesome_rounded;
    }
  }

  Color _colorFor(String option) {
    switch (option.toLowerCase()) {
      case 'jamming':
      case 'music':
        return AppColors.coral;
      case 'cycling':
        return AppColors.blue;
      case 'walks':
        return AppColors.cyan;
      case 'gaming':
        return AppColors.violet;
      case 'fitness':
        return AppColors.mint;
      case 'art':
        return AppColors.mango;
      default:
        return AppColors.violet;
    }
  }
}
