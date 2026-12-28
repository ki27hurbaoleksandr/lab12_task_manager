import 'package:equatable/equatable.dart';

/// Пріоритет завдання. Enum замість рядка: компілятор контролює
/// допустимі значення, тому неможливо створити завдання з
/// пріоритетом «середнiй» (друкарська помилка) або порожнім рядком.
enum TaskPriority {
  low('низький'),
  medium('середній'),
  high('високий');

  const TaskPriority(this.label);

  /// Підпис для відображення в інтерфейсі.
  final String label;
}

/// Завдання списку. Модель незмінна (усі поля `final`),
/// зміни стану виконуються через [copyWith].
class Task extends Equatable {
  const Task({
    required this.id,
    required this.title,
    required this.priority,
    this.isDone = false,
  });

  final String id;
  final String title;
  final TaskPriority priority;
  final bool isDone;

  Task copyWith({String? title, TaskPriority? priority, bool? isDone}) {
    return Task(
      id: id,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      isDone: isDone ?? this.isDone,
    );
  }

  @override
  List<Object?> get props => [id, title, priority, isDone];
}
