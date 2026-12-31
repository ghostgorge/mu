@echo off
chcp 65001 >nul
cd /d "%~dp0"

if not exist .env (
  copy .env.example .env >nul
  echo Fill in ADMIN_PASSWORD and GM_PASSWORD, save, then close Notepad.
  notepad .env
)

docker compose up -d
if errorlevel 1 goto failed

docker compose run --rm tune --first-run
if %errorlevel%==3 goto done
if errorlevel 1 goto failed
docker compose restart openmu
if errorlevel 1 goto failed

:done
echo.
echo Server is starting, ready in about 30 seconds.
echo Admin panel: http://localhost:8088
pause
exit /b 0

:failed
echo.
echo FAILED. Is Docker Desktop running? See the message above.
pause
exit /b 1
