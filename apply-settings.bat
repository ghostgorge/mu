@echo off
chcp 65001 >nul
cd /d "%~dp0"

docker compose up -d
if errorlevel 1 goto failed
docker compose run --rm tune
if errorlevel 1 goto failed
docker compose restart openmu
if errorlevel 1 goto failed

echo.
echo Settings applied, ready in about 30 seconds.
pause
exit /b 0

:failed
echo.
echo FAILED. See the message above.
pause
exit /b 1
