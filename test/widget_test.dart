import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:daily_tracker/injection_container.dart';
import 'package:daily_tracker/main.dart';

class _FakePathProviderPlatform extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  @override
  Future<String?> getApplicationDocumentsPath() async => Directory.systemTemp.path;
}

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    PathProviderPlatform.instance = _FakePathProviderPlatform();
    await initializeDateFormatting('ru');
    setupInjection();
  });

  testWidgets('App launches and shows today overview', (WidgetTester tester) async {
    await tester.pumpWidget(const SelfDevDiaryApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Привычки'), findsWidgets);
    expect(find.text('Настроение'), findsWidgets);
    expect(find.text('Дела'), findsWidgets);
  });
}
