import 'package:equatable/equatable.dart';

class MoodEntry extends Equatable {
  final String id;
  final String dateKey;
  final int score; // 1-10
  final String? note;
  final DateTime createdAt;

  const MoodEntry({
    required this.id,
    required this.dateKey,
    required this.score,
    this.note,
    required this.createdAt,
  });

  MoodEntry copyWith({int? score, String? note}) {
    return MoodEntry(
      id: id,
      dateKey: dateKey,
      score: score ?? this.score,
      note: note ?? this.note,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [id, dateKey, score, note, createdAt];
}
