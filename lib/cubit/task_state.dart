import 'package:equatable/equatable.dart';

import '../models/task.dart';

/// Етап останньої операції додавання.
enum TaskStatus { initial, submitting, success, failure }

/// Причина відмови. Текст для користувача підбирає UI (див. AppStrings).
enum TaskError { emptyTitle, titleTooLong, storage }

/// Незмінний стан списку завдань. Equatable порівнює стани за значенням —
/// без цього blocTest не зміг би зіставити очікувані стани з фактичними.
class TaskState extends Equatable {
  const TaskState({
    this.tasks = const <Task>[],
    this.status = TaskStatus.initial,
    this.error,
  });

  final List<Task> tasks;
  final TaskStatus status;
  final TaskError? error;

  int get activeCount => tasks.where((task) => !task.isDone).length;

  /// `error` не успадковується: кожен новий стан або явно містить помилку,
  /// або не містить жодної.
  TaskState copyWith({
    List<Task>? tasks,
    TaskStatus? status,
    TaskError? error,
  }) {
    return TaskState(
      tasks: tasks ?? this.tasks,
      status: status ?? this.status,
      error: error,
    );
  }

  @override
  List<Object?> get props => [tasks, status, error];
}
