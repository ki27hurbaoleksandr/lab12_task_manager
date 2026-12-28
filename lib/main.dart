import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/app_strings.dart';
import 'cubit/task_cubit.dart';
import 'screens/add_task_screen.dart';
import 'screens/task_list_screen.dart';
import 'services/task_repository.dart';

void main() {
  runApp(const TaskManagerApp());
}

class TaskManagerApp extends StatelessWidget {
  const TaskManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TaskCubit>(
      create: (_) => TaskCubit(repository: TaskRepository()),
      child: MaterialApp(
        title: AppStrings.appTitle,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
        initialRoute: TaskListScreen.routeName,
        routes: {
          TaskListScreen.routeName: (_) => const TaskListScreen(),
          AddTaskScreen.routeName: (_) => const AddTaskScreen(),
        },
      ),
    );
  }
}
