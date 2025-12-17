@echo off
echo Starting Flutter Web with Web Security Disabled (CORS bypass)...
flutter run -d chrome --web-browser-flag "--disable-web-security"
pause
