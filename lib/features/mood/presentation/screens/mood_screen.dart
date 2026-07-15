import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_utils.dart';
import '../../domain/mood_entry.dart';
import '../providers/mood_provider.dart';
import '../widgets/mood_slider.dart';
import 'edit_mood_entry_screen.dart';

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  final _noteController = TextEditingController();
  int _selectedScore = 5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<MoodProvider>();
      await provider.load();
      _syncFormFromToday(provider);
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _syncFormFromToday(MoodProvider provider) {
    final today = provider.todayEntry;
    if (!mounted) return;
    setState(() {
      _selectedScore = today?.score ?? 5;
      _noteController.text = today?.note ?? '';
    });
  }

  Future<void> _save() async {
    await context.read<MoodProvider>().logToday(
          _selectedScore,
          note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Настроение сохранено')),
      );
    }
  }

  bool _isToday(String dateKey) => dateKey == AppDateUtils.formatDateKey(AppDateUtils.todayKey());

  Future<void> _editEntry(MoodEntry entry) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => EditMoodEntryScreen(entry: entry)),
    );
    if (!mounted || !_isToday(entry.dateKey)) return;
    _syncFormFromToday(context.read<MoodProvider>());
  }

  Future<void> _deleteEntry(MoodEntry entry) async {
    await context.read<MoodProvider>().deleteEntry(entry.id);
    if (!mounted || !_isToday(entry.dateKey)) return;
    _syncFormFromToday(context.read<MoodProvider>());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.moodTitle)),
      body: Consumer<MoodProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.entries.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                AppStrings.moodHowAreYou,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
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
              const SizedBox(height: 24),
              if (provider.entries.isNotEmpty) ...[
                Text('История', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ...provider.entries.map((e) => _MoodHistoryTile(
                      entry: e,
                      onEdit: () => _editEntry(e),
                      onDelete: () => _deleteEntry(e),
                    )),
              ] else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    AppStrings.noMoodEntries,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Theme.of(context).colorScheme.outline),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

enum _MoodMenuAction { edit, delete }

class _MoodHistoryTile extends StatelessWidget {
  final MoodEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _MoodHistoryTile({required this.entry, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final date = DateTime.parse(entry.dateKey);
    final isToday = entry.dateKey == AppDateUtils.formatDateKey(AppDateUtils.todayKey());
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.moodScale[entry.score - 1],
          child: Text('${entry.score}', style: const TextStyle(color: Colors.white)),
        ),
        title: Text(isToday ? 'Сегодня' : AppDateUtils.formatHumanDate(date)),
        subtitle: entry.note != null && entry.note!.isNotEmpty ? Text(entry.note!) : null,
        trailing: PopupMenuButton<_MoodMenuAction>(
          icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
          onSelected: (action) {
            switch (action) {
              case _MoodMenuAction.edit:
                onEdit();
              case _MoodMenuAction.delete:
                onDelete();
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: _MoodMenuAction.edit,
              child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Изменить')),
            ),
            PopupMenuItem(
              value: _MoodMenuAction.delete,
              child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Удалить')),
            ),
          ],
        ),
      ),
    );
  }
}
