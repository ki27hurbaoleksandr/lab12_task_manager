@echo off
rem Lab 12: unit tests, then three e2e runs
cd /d "%~dp0"
call flutter create --platforms android --project-name task_manager . || goto fail
call flutter pub get || goto fail
call flutter test || goto fail
echo.
echo === Screenshot 1: flutter test. Start the Android emulator before continuing ===
pause
call flutter build apk --release || goto fail
adb install -r build\app\outputs\flutter-apk\app-release.apk || goto fail
cls
for %%i in (1 2 3) do (
  echo === Run %%i of 3 ===
  call maestro test .maestro || goto fail
)
echo === Screenshot 2: three Maestro runs ===
pause
exit /b 0
:fail
echo === FAILED: see the message above ===
pause
exit /b 1
