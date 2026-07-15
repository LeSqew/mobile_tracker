import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_utils.dart';
import '../../domain/mood_entry.dart';
import '../providers/mood_provider.dart';
import '../widgets/mood_slider.dart';

class EditMoodEntryScreen extends StatefulWidget {
  final MoodEntry entry;

  const EditMoodEntryScreen({super.key, required this.entry});

  @override
  State<EditMoodEntryScreen> createState() => _EditMoodEntryScreenState();
}

class _EditMoodEntryScreenState extends State<EditMoodEntryScreen> {
  late int _selectedScore;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _selectedScore = widget.entry.score;
    _noteController = TextEditingController(text: widget.entry.note ?? '');
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await context.read<MoodProvider>().updateEntry(
          widget.entry,
          _selectedScore,
          note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final date = DateTime.parse(widget.entry.dateKey);
    return Scaffold(
      appBar: AppBar(title: Text(AppDateUtils.formatHumanDate(date))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            MoodSlider(
              selected: _selectedScore,
              onChanged: (score) => setState(() => _selectedScore = score),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: AppStrings.moodNoteLabel),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                child: const Text(AppStrings.save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
