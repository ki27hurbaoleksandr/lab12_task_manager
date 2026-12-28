import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../models/task.dart';

/// Рядок списку завдань. Віджет не звертається до Cubit напряму —
/// він отримує дані та колбеки, тому його легко тестувати окремо.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  static const _priorityColors = <TaskPriority, Color>{
    TaskPriority.low: Colors.green,
    TaskPriority.medium: Colors.orange,
    TaskPriority.high: Colors.red,
  };

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Checkbox(
        value: task.isDone,
        onChanged: (_) => onToggle(),
      ),
      title: Text(
        task.title,
        style: task.isDone
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: Text('${AppStrings.priorityLabel}: ${task.priority.label}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 12, color: _priorityColors[task.priority]),
          IconButton(
            tooltip: AppStrings.deleteTooltip,
            icon: const Icon(Icons.delete_outline),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
