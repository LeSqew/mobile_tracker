import 'package:get_it/get_it.dart';

import 'features/habits/data/habit_repository_impl.dart';
import 'features/habits/domain/habit_repository.dart';
import 'features/mood/data/mood_repository_impl.dart';
import 'features/mood/domain/mood_repository.dart';
import 'features/todos/data/todo_repository_impl.dart';
import 'features/todos/domain/todo_repository.dart';
import 'shared/database/database_helper.dart';

final sl = GetIt.instance;

void setupInjection() {
  sl.registerLazySingleton(() => DatabaseHelper());

  sl.registerLazySingleton<HabitRepository>(() => HabitRepositoryImpl(sl()));
  sl.registerLazySingleton<MoodRepository>(() => MoodRepositoryImpl(sl()));
  sl.registerLazySingleton<TodoRepository>(() => TodoRepositoryImpl(sl()));
}
