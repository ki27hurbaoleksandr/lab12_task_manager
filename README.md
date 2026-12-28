# task_manager: лабораторна робота 12 (СТП)

Застосунок «Список завдань» з unit-, віджет- та e2e-тестами.

## Підготовка
```
flutter create --platforms android --project-name task_manager .
flutter pub get
```
Перша команда лише додає теку `android/` і не змінює наявні файли.

## Unit- та віджет-тести
```
flutter analyze --no-fatal-infos
flutter test --coverage
```

## E2e (потрібні запущений Android-емулятор і Maestro)
```
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
maestro test .maestro
```
Команду `maestro test .maestro` виконати щонайменше 3 рази.

## CI
`.github/workflows/tests.yml`: unit-тести на кожен push, e2e на pull request.
Теку `android/` треба додати в репозиторій, інакше APK у CI не збереться.
