import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_strings.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/analytics/presentation/providers/analytics_provider.dart';
import 'features/habits/presentation/providers/habit_provider.dart';
import 'features/mood/presentation/providers/mood_provider.dart';
import 'features/todos/presentation/providers/todo_provider.dart';
import 'injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ru');
  setupInjection();
  runApp(const SelfDevDiaryApp());
}

class SelfDevDiaryApp extends StatelessWidget {
  const SelfDevDiaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HabitProvider(sl())),
        ChangeNotifierProvider(create: (_) => MoodProvider(sl())),
        ChangeNotifierProvider(create: (_) => TodoProvider(sl())),
        ChangeNotifierProvider(create: (_) => AnalyticsProvider(sl(), sl(), sl())),
      ],
      child: MaterialApp.router(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: appRouter,
      ),
    );
  }
}
