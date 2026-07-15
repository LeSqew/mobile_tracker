import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Prompts for an exact numeric value (e.g. "how many glasses of water did
/// you actually drink"), pre-filled with [initial]. Returns null if cancelled.
Future<int?> showExactValueDialog(
  BuildContext context, {
  required int initial,
  String? unit,
}) {
  final controller = TextEditingController(text: '$initial');
  return showDialog<int>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Точное значение'),
      content: TextField(
        controller: controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: unit == null ? 'Значение' : 'Значение ($unit)'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: () {
            final value = int.tryParse(controller.text.trim());
            Navigator.of(dialogContext).pop(value);
          },
          child: const Text('Сохранить'),
        ),
      ],
    ),
  );
}

/// A prominent, clearly tappable chip showing the current numeric value that
/// opens [showExactValueDialog] — kept visually separate from the plain
/// "X of Y" progress text so it doesn't get lost as tiny inline text.
class ExactValueChip extends StatelessWidget {
  final int value;
  final String? unit;
  final ValueChanged<int> onSetValue;

  const ExactValueChip({super.key, required this.value, required this.unit, required this.onSetValue});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () async {
        final newValue = await showExactValueDialog(context, initial: value, unit: unit);
        if (newValue != null) onSetValue(newValue);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$value',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.edit, size: 14, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
