@echo off
powershell -NoProfile -Command "Remove-Item (Join-Path ([Environment]::GetFolderPath('Startup')) 'DynamicIsland.lnk') -ErrorAction SilentlyContinue"
echo.
echo Removed the Dynamic Island from startup.
echo.
pause
