import '../models/task.dart';

/// Сховище завдань. Відокремлює зберігання даних від шару стану:
/// щоб перейти на базу даних або REST API, достатньо замінити цей клас,
/// не чіпаючи ні Cubit, ні екрани.
class TaskRepository {
  final List<Task> _storage = <Task>[];
  int _lastId = 0;

  List<Task> fetchAll() => List<Task>.unmodifiable(_storage);

  Task create(String title, TaskPriority priority) {
    final task = Task(
      id: 'task_${++_lastId}',
      title: title.trim(),
      priority: priority,
    );
    _storage.add(task);
    return task;
  }

  void update(Task task) {
    final index = _storage.indexWhere((item) => item.id == task.id);
    if (index != -1) {
      _storage[index] = task;
    }
  }

  void delete(String id) => _storage.removeWhere((task) => task.id == id);
}
