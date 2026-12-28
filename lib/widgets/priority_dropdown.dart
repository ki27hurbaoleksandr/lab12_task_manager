import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../models/task.dart';

/// Вибір пріоритету. Винесено з екрана в окремий віджет,
/// щоб `build()` екрана лишався коротким і читабельним.
class PriorityDropdown extends StatelessWidget {
  const PriorityDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final TaskPriority value;
  final ValueChanged<TaskPriority> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<TaskPriority>(
      initialValue: value,
      decoration: const InputDecoration(
        labelText: AppStrings.priorityLabel,
        prefixIcon: Icon(Icons.flag_outlined),
        border: OutlineInputBorder(),
      ),
      items: [
        for (final priority in TaskPriority.values)
          DropdownMenuItem<TaskPriority>(
            value: priority,
            child: Text(priority.label),
          ),
      ],
      onChanged: (priority) {
        if (priority != null) onChanged(priority);
      },
    );
  }
}
