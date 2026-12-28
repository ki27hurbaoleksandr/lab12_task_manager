import 'package:bloc/bloc.dart';

import '../models/task.dart';
import '../services/task_repository.dart';
import 'task_state.dart';

/// Бізнес-логіка списку завдань. Не залежить від Flutter,
/// тому тестується без запуску інтерфейсу.
class TaskCubit extends Cubit<TaskState> {
  TaskCubit({required TaskRepository repository})
      : _repository = repository,
        super(const TaskState());

  /// Найбільша допустима довжина назви (після обрізання пробілів).
  static const maxTitleLength = 100;

  final TaskRepository _repository;

  void addTask(String title, TaskPriority priority) {
    // Проміжний стан потрібен і для повторної помилки: два однакові стани
    // failure поспіль Cubit не розіслав би, і SnackBar не з'явився б удруге.
    emit(state.copyWith(status: TaskStatus.submitting));

    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      _fail(TaskError.emptyTitle);
      return;
    }
    if (trimmed.length > maxTitleLength) {
      _fail(TaskError.titleTooLong);
      return;
    }

    try {
      _repository.create(trimmed, priority);
      emit(
        state.copyWith(
          tasks: _repository.fetchAll(),
          status: TaskStatus.success,
        ),
      );
    } on Exception {
      _fail(TaskError.storage);
    }
  }

  void toggleTask(String id) {
    final index = state.tasks.indexWhere((task) => task.id == id);
    if (index == -1) return;
    final task = state.tasks[index];
    _repository.update(task.copyWith(isDone: !task.isDone));
    emit(state.copyWith(tasks: _repository.fetchAll()));
  }

  void removeTask(String id) {
    _repository.delete(id);
    emit(state.copyWith(tasks: _repository.fetchAll()));
  }

  void _fail(TaskError error) =>
      emit(state.copyWith(status: TaskStatus.failure, error: error));
}
