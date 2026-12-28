import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/app_strings.dart';
import '../core/test_ids.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';
import '../widgets/task_tile.dart';
import 'add_task_screen.dart';

/// Головний екран — список завдань.
class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  static const routeName = '/';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<TaskCubit, TaskState>(
          builder: (context, state) => Text(
            '${AppStrings.appTitle} · ${state.activeCount}',
          ),
        ),
      ),
      body: BlocBuilder<TaskCubit, TaskState>(
        builder: (context, state) {
          if (state.tasks.isEmpty) {
            return const Center(child: Text(AppStrings.emptyListHint));
          }
          return ListView.builder(
            itemCount: state.tasks.length,
            itemBuilder: (context, index) {
              final task = state.tasks[index];
              return TaskTile(
                key: ValueKey(task.id),
                task: task,
                onToggle: () => context.read<TaskCubit>().toggleTask(task.id),
                onDelete: () => context.read<TaskCubit>().removeTask(task.id),
              );
            },
          );
        },
      ),
      floatingActionButton: Semantics(
        identifier: TestIds.addTaskButton,
        child: FloatingActionButton(
          tooltip: AppStrings.addTooltip,
          onPressed: () =>
              Navigator.of(context).pushNamed(AddTaskScreen.routeName),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
