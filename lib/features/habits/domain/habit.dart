import 'package:equatable/equatable.dart';

enum HabitType { binary, numeric }

class Habit extends Equatable {
  final String id;
  final String name;
  final HabitType type;
  final int? targetValue;
  final String? unit;
  final DateTime createdAt;
  final bool archived;

  const Habit({
    required this.id,
    required this.name,
    this.type = HabitType.binary,
    this.targetValue,
    this.unit,
    required this.createdAt,
    this.archived = false,
  });

  Habit copyWith({
    String? name,
    bool? archived,
    int? targetValue,
    String? unit,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      type: type,
      targetValue: targetValue ?? this.targetValue,
      unit: unit ?? this.unit,
      createdAt: createdAt,
      archived: archived ?? this.archived,
    );
  }

  @override
  List<Object?> get props => [id, name, type, targetValue, unit, createdAt, archived];
}

/// A single day's progress for a habit: [completed] for binary habits,
/// [value] (compared against [Habit.targetValue]) for numeric habits.
class HabitLog extends Equatable {
  final String id;
  final String habitId;
  final String dateKey;
  final bool completed;
  final int value;

  const HabitLog({
    required this.id,
    required this.habitId,
    required this.dateKey,
    required this.completed,
    this.value = 0,
  });

  HabitLog copyWith({bool? completed, int? value}) {
    return HabitLog(
      id: id,
      habitId: habitId,
      dateKey: dateKey,
      completed: completed ?? this.completed,
      value: value ?? this.value,
    );
  }

  @override
  List<Object?> get props => [id, habitId, dateKey, completed, value];
}
