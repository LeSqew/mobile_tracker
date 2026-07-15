import 'package:flutter/foundation.dart';

import '../../../../core/utils/date_utils.dart';
import '../../domain/mood_entry.dart';
import '../../domain/mood_repository.dart';

class MoodProvider extends ChangeNotifier {
  final MoodRepository _repository;

  MoodProvider(this._repository);

  List<MoodEntry> _entries = [];
  MoodEntry? _todayEntry;
  bool _isLoading = false;

  List<MoodEntry> get entries => List.unmodifiable(_entries);
  MoodEntry? get todayEntry => _todayEntry;
  bool get isLoading => _isLoading;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    final todayKey = AppDateUtils.formatDateKey(AppDateUtils.todayKey());
    _entries = await _repository.getEntries();
    _todayEntry = await _repository.getEntryForDate(todayKey);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> logToday(int score, {String? note}) async {
    final todayKey = AppDateUtils.formatDateKey(AppDateUtils.todayKey());
    await _repository.upsertEntry(dateKey: todayKey, score: score, note: note);
    await load();
  }

  Future<void> updateEntry(MoodEntry entry, int score, {String? note}) async {
    await _repository.upsertEntry(dateKey: entry.dateKey, score: score, note: note);
    await load();
  }

  Future<void> deleteEntry(String entryId) async {
    await _repository.deleteEntry(entryId);
    await load();
  }
}
