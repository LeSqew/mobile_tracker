import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../domain/habit.dart';
import '../providers/habit_provider.dart';

class AddHabitScreen extends StatefulWidget {
  final Habit? habit;

  const AddHabitScreen({super.key, this.habit});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  late final TextEditingController _unitController;
  late HabitType _type;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _targetController = TextEditingController(text: '${habit?.targetValue ?? 8}');
    _unitController = TextEditingController(text: habit?.unit ?? '');
    _type = habit?.type ?? HabitType.binary;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final provider = context.read<HabitProvider>();
    if (_isEditing) {
      final target = int.tryParse(_targetController.text.trim());
      await provider.updateHabit(
        widget.habit!,
        name: name,
        targetValue: target,
        unit: _unitController.text,
      );
    } else if (_type == HabitType.binary) {
      await provider.addBinaryHabit(name);
    } else {
      final target = int.tryParse(_targetController.text.trim()) ?? 0;
      if (target <= 0) return;
      await provider.addNumericHabit(name, target, _unitController.text);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? AppStrings.edit : AppStrings.addHabit)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              autofocus: true,
              decoration: const InputDecoration(labelText: AppStrings.habitName),
            ),
            const SizedBox(height: 16),
            if (_isEditing)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _type == HabitType.binary ? 'Тип: обычная привычка' : 'Тип: с нормой',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            else
              SegmentedButton<HabitType>(
                segments: const [
                  ButtonSegment(value: HabitType.binary, label: Text('Обычная')),
                  ButtonSegment(value: HabitType.numeric, label: Text('С нормой')),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() => _type = s.first),
              ),
            if (_type == HabitType.numeric) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _targetController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Норма в день'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _unitController,
                      decoration: const InputDecoration(labelText: 'Единица (стаканов, мин...)'),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _submit,
              child: const Text(AppStrings.save),
            ),
          ],
        ),
      ),
    );
  }
}
