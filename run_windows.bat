@echo off
chcp 65001 >nul
cd /d "%~dp0"
flutter clean
if errorlevel 1 goto error
flutter pub get
if errorlevel 1 goto error
flutter run -d windows
pause
exit /b 0
:error
echo Не вдалося виконати команду Flutter. Перевірте повідомлення вище.
pause
exit /b 1
