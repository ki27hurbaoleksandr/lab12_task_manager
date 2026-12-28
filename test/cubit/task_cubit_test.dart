import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_manager/cubit/task_cubit.dart';
import 'package:task_manager/cubit/task_state.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/services/task_repository.dart';
import 'package:test/test.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late MockTaskRepository repository;

  const task = Task(
    id: 'task_1',
    title: 'Підготувати звіт',
    priority: TaskPriority.high,
  );
  const submitting = TaskState(status: TaskStatus.submitting);

  setUpAll(() {
    // Потрібно для any() на місці аргументу типу TaskPriority / Task.
    registerFallbackValue(TaskPriority.medium);
    registerFallbackValue(task);
  });

  setUp(() => repository = MockTaskRepository());

  TaskCubit buildCubit() => TaskCubit(repository: repository);

  void stubCreate() {
    when(() => repository.create(any(), any())).thenReturn(task);
    when(() => repository.fetchAll()).thenReturn(const [task]);
  }

  test('початковий стан — порожній список без помилки', () {
    expect(buildCubit().state, const TaskState());
  });

  group('addTask: успіх', () {
    blocTest<TaskCubit, TaskState>(
      'зберігає завдання і видає [submitting, success]',
      setUp: stubCreate,
      build: buildCubit,
      act: (cubit) => cubit.addTask('Підготувати звіт', TaskPriority.high),
      expect: () => const [
        submitting,
        TaskState(tasks: [task], status: TaskStatus.success),
      ],
      verify: (_) {
        verify(
          () => repository.create('Підготувати звіт', TaskPriority.high),
        ).called(1);
      },
    );

    blocTest<TaskCubit, TaskState>(
      'обрізає пробіли на краях назви',
      setUp: stubCreate,
      build: buildCubit,
      act: (cubit) => cubit.addTask('  Підготувати звіт  ', TaskPriority.high),
      verify: (_) {
        verify(
          () => repository.create('Підготувати звіт', TaskPriority.high),
        ).called(1);
      },
    );
  });

  group('addTask: помилка', () {
    for (final title in ['', '   ', '\t\n']) {
      blocTest<TaskCubit, TaskState>(
        'назву ${title.codeUnits} відхиляє і не звертається до сховища',
        build: buildCubit,
        act: (cubit) => cubit.addTask(title, TaskPriority.low),
        expect: () => const [
          submitting,
          TaskState(status: TaskStatus.failure, error: TaskError.emptyTitle),
        ],
        verify: (_) => verifyNever(() => repository.create(any(), any())),
      );
    }

    blocTest<TaskCubit, TaskState>(
      'повторна помилка надсилається ще раз',
      build: buildCubit,
      act: (cubit) => cubit
        ..addTask('', TaskPriority.low)
        ..addTask('', TaskPriority.low),
      expect: () => const [
        submitting,
        TaskState(status: TaskStatus.failure, error: TaskError.emptyTitle),
        submitting,
        TaskState(status: TaskStatus.failure, error: TaskError.emptyTitle),
      ],
    );

    blocTest<TaskCubit, TaskState>(
      'виняток сховища дає failure і зберігає попередній список',
      setUp: () => when(() => repository.create(any(), any()))
          .thenThrow(Exception('disk full')),
      build: buildCubit,
      seed: () => const TaskState(tasks: [task]),
      act: (cubit) => cubit.addTask('Нове завдання', TaskPriority.low),
      expect: () => const [
        TaskState(tasks: [task], status: TaskStatus.submitting),
        TaskState(
          tasks: [task],
          status: TaskStatus.failure,
          error: TaskError.storage,
        ),
      ],
    );
  });

  group('addTask: межа довжини назви', () {
    // Числа записано явно, а не через TaskCubit.maxTitleLength: інакше
    // тест змінювався б разом із кодом і не помітив би зміни вимоги.
    for (final length in [1, 99, 100]) {
      blocTest<TaskCubit, TaskState>(
        'назву з $length символів приймає',
        setUp: stubCreate,
        build: buildCubit,
        act: (cubit) => cubit.addTask('a' * length, TaskPriority.medium),
        verify: (cubit) {
          expect(cubit.state.status, TaskStatus.success);
          verify(
            () => repository.create('a' * length, TaskPriority.medium),
          ).called(1);
        },
      );
    }

    blocTest<TaskCubit, TaskState>(
      'назву зі 101 символу відхиляє',
      build: buildCubit,
      act: (cubit) => cubit.addTask('a' * 101, TaskPriority.medium),
      expect: () => const [
        submitting,
        TaskState(status: TaskStatus.failure, error: TaskError.titleTooLong),
      ],
      verify: (_) => verifyNever(() => repository.create(any(), any())),
    );
  });

  group('toggleTask і removeTask', () {
    final doneTask = task.copyWith(isDone: true);

    blocTest<TaskCubit, TaskState>(
      'toggleTask позначає завдання виконаним',
      setUp: () => when(() => repository.fetchAll()).thenReturn([doneTask]),
      build: buildCubit,
      seed: () => const TaskState(tasks: [task]),
      act: (cubit) => cubit.toggleTask('task_1'),
      expect: () => [
        TaskState(tasks: [doneTask]),
      ],
      verify: (cubit) {
        verify(() => repository.update(doneTask)).called(1);
        expect(cubit.state.activeCount, 0);
      },
    );

    blocTest<TaskCubit, TaskState>(
      'toggleTask з невідомим id нічого не змінює',
      build: buildCubit,
      seed: () => const TaskState(tasks: [task]),
      act: (cubit) => cubit.toggleTask('немає'),
      expect: () => const <TaskState>[],
      verify: (_) => verifyNever(() => repository.update(any())),
    );

    blocTest<TaskCubit, TaskState>(
      'removeTask видаляє завдання',
      setUp: () => when(() => repository.fetchAll()).thenReturn(const []),
      build: buildCubit,
      seed: () => const TaskState(tasks: [task]),
      act: (cubit) => cubit.removeTask('task_1'),
      expect: () => const [TaskState()],
      verify: (_) => verify(() => repository.delete('task_1')).called(1),
    );
  });
}
