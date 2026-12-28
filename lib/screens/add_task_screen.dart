import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/app_strings.dart';
import '../core/test_ids.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';
import '../models/task.dart';
import '../widgets/priority_dropdown.dart';

/// Екран додавання завдання.
class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  static const routeName = '/add-task';

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _titleController = TextEditingController();
  TaskPriority _selectedPriority = TaskPriority.medium;

  @override
  void dispose() {
    // Контролер володіє ресурсами; без звільнення — витік пам'яті.
    _titleController.dispose();
    super.dispose();
  }

  void _save() => context
      .read<TaskCubit>()
      .addTask(_titleController.text, _selectedPriority);

  void _onStateChanged(BuildContext context, TaskState state) {
    if (state.status == TaskStatus.success) {
      Navigator.of(context).pop();
      return;
    }
    final message = switch (state.error) {
      TaskError.emptyTitle => AppStrings.emptyTitleError,
      TaskError.titleTooLong => AppStrings.titleTooLongError,
      TaskError.storage => AppStrings.storageError,
      null => null,
    };
    if (message != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.addTaskTitle)),
      body: BlocListener<TaskCubit, TaskState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStateChanged,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  identifier: TestIds.titleField,
                  child: TextField(
                    controller: _titleController,
                    autofocus: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _save(),
                    decoration: const InputDecoration(
                      labelText: AppStrings.taskNameLabel,
                      prefixIcon: Icon(Icons.edit_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                PriorityDropdown(
                  value: _selectedPriority,
                  onChanged: (priority) =>
                      setState(() => _selectedPriority = priority),
                ),
                const SizedBox(height: 24),
                Semantics(
                  identifier: TestIds.saveButton,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text(AppStrings.saveButton),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
