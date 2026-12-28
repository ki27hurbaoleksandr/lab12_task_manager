import 'package:task_manager/models/task.dart';
import 'package:task_manager/services/task_repository.dart';
import 'package:test/test.dart';

void main() {
  late TaskRepository repository;

  setUp(() => repository = TaskRepository());

  test('create видає унікальні id і зберігає порядок', () {
    final first = repository.create('Перше', TaskPriority.low);
    final second = repository.create('Друге', TaskPriority.high);

    expect(first.id, isNot(second.id));
    expect(repository.fetchAll(), [first, second]);
  });

  test('id не повторюється після видалення', () {
    final first = repository.create('Перше', TaskPriority.low);
    repository.delete(first.id);

    expect(repository.create('Друге', TaskPriority.low).id, isNot(first.id));
    expect(repository.fetchAll(), hasLength(1));
  });

  test('update змінює лише завдання з тим самим id', () {
    final first = repository.create('Перше', TaskPriority.low);
    final second = repository.create('Друге', TaskPriority.low);

    repository.update(second.copyWith(isDone: true));

    expect(repository.fetchAll(), [first, second.copyWith(isDone: true)]);
  });

  test('список fetchAll не можна змінити ззовні', () {
    repository.create('Перше', TaskPriority.low);

    expect(() => repository.fetchAll().clear(), throwsUnsupportedError);
  });
}
