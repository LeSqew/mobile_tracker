import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class MoodSlider extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;

  const MoodSlider({super.key, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.moodScale[selected - 1];
    return Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: color,
          child: Text(
            '$selected',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
        ),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: color,
            thumbColor: color,
            overlayColor: color.withValues(alpha: 0.2),
          ),
          child: Slider(
            value: selected.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            label: '$selected',
            onChanged: (value) => onChanged(value.round()),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('1', style: TextStyle(color: AppColors.textSecondary)),
              Text('10', style: TextStyle(color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}
