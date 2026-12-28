import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:task_manager/core/app_strings.dart';
import 'package:task_manager/main.dart';

void main() {
  testWidgets('додане завдання з\'являється у списку', (tester) async {
    await tester.pumpWidget(const TaskManagerApp());
    expect(find.text(AppStrings.emptyListHint), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Підготувати звіт');
    await tester.tap(find.text(AppStrings.saveButton));
    await tester.pumpAndSettle();

    expect(find.text('Підготувати звіт'), findsOneWidget);
    expect(find.text('${AppStrings.appTitle} · 1'), findsOneWidget);
  });

  testWidgets('порожнє поле показує SnackBar з помилкою', (tester) async {
    await tester.pumpWidget(const TaskManagerApp());
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.saveButton));
    await tester.pump();

    expect(find.text(AppStrings.emptyTitleError), findsOneWidget);
    expect(find.text(AppStrings.addTaskTitle), findsOneWidget);
  });
}
