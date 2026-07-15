import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../providers/todo_provider.dart';
import '../widgets/todo_tile.dart';
import 'add_todo_screen.dart';
import 'todos_history_screen.dart';

class TodosScreen extends StatefulWidget {
  const TodosScreen({super.key});

  @override
  State<TodosScreen> createState() => _TodosScreenState();
}

class _TodosScreenState extends State<TodosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TodoProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.todosTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'История',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const TodosHistoryScreen()),
            ),
          ),
        ],
      ),
      body: Consumer<TodoProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.todayTodos.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.todayTodos.isEmpty) {
            return Center(
              child: Text(
                AppStrings.noTodos,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.outline),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: provider.load,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: provider.todayTodos.isEmpty
                                ? 0
                                : provider.completedTodayCount / provider.todayTodos.length,
                            minHeight: 8,
                            backgroundColor: AppColors.background,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${provider.completedTodayCount}/${provider.todayTodos.length}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.todayTodos.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final todo = provider.todayTodos[index];
                      return TodoTile(
                        todo: todo,
                        onToggle: () => provider.toggleCompleted(todo),
                        onEdit: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => AddTodoScreen(todo: todo)),
                        ),
                        onDelete: () => provider.deleteTodo(todo.id),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'todos_fab',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AddTodoScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
