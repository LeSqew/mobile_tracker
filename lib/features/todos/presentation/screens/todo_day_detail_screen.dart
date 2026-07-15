import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../injection_container.dart';
import '../../domain/todo_item.dart';
import '../../domain/todo_repository.dart';
import '../providers/todo_day_detail_provider.dart';
import '../widgets/todo_tile.dart';

class TodoDayDetailScreen extends StatefulWidget {
  final DateTime date;

  const TodoDayDetailScreen({super.key, required this.date});

  @override
  State<TodoDayDetailScreen> createState() => _TodoDayDetailScreenState();
}

class _TodoDayDetailScreenState extends State<TodoDayDetailScreen> {
  late final TodoDayDetailProvider _provider;
  late final String _dateKey;

  @override
  void initState() {
    super.initState();
    _dateKey = AppDateUtils.formatDateKey(widget.date);
    _provider = TodoDayDetailProvider(sl<TodoRepository>());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.load(_dateKey);
    });
  }

  Future<void> _promptAndAdd() async {
    final title = await _promptForTitle(context, initial: '');
    if (title != null && title.isNotEmpty) {
      await _provider.addTodo(_dateKey, title);
    }
  }

  Future<void> _promptAndEdit(TodoItem todo) async {
    final title = await _promptForTitle(context, initial: todo.title);
    if (title != null && title.isNotEmpty) {
      await _provider.updateTitle(todo, title);
    }
  }

  Future<String?> _promptForTitle(BuildContext context, {required String initial}) {
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(initial.isEmpty ? 'Новое дело' : 'Изменить дело'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        appBar: AppBar(title: Text(AppDateUtils.formatHumanDate(widget.date))),
        body: Consumer<TodoDayDetailProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading && provider.todos.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (provider.todos.isEmpty) {
              return Center(
                child: Text(
                  'В этот день не было дел',
                  style: TextStyle(color: Theme.of(context).colorScheme.outline),
                ),
              );
            }
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: provider.todos.isEmpty
                                ? 0
                                : provider.completedCount / provider.todos.length,
                            minHeight: 8,
                            backgroundColor: AppColors.background,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${provider.completedCount}/${provider.todos.length}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.todos.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final todo = provider.todos[index];
                      return TodoTile(
                        todo: todo,
                        onToggle: () => provider.toggleCompleted(todo),
                        onEdit: () => _promptAndEdit(todo),
                        onDelete: () => provider.deleteTodo(todo),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: 'todo_day_detail_fab',
          onPressed: _promptAndAdd,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
