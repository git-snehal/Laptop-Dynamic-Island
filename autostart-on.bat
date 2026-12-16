@echo off
setlocal
cd /d "%~dp0"
set "DI_DIR=%cd%"

rem The Startup shortcut points straight at pythonw.exe (no script in between), and the
rem folder is unblocked, so Windows no longer asks "Do you want to open this file?" at login.

set "DI_PYW="
if exist ".venv\Scripts\pythonw.exe" set "DI_PYW=%cd%\.venv\Scripts\pythonw.exe"
if not defined DI_PYW (
  for /f "delims=" %%i in ('py -c "import sys,os;print(os.path.join(os.path.dirname(sys.executable),'pythonw.exe'))" 2^>nul') do set "DI_PYW=%%i"
)
if not defined DI_PYW (
  for /f "delims=" %%i in ('python -c "import sys,os;print(os.path.join(os.path.dirname(sys.executable),'pythonw.exe'))" 2^>nul') do set "DI_PYW=%%i"
)
if not defined DI_PYW (
  echo [X] Python was not found. Run run.bat first.
  pause
  goto :eof
)
if not exist "%DI_PYW%" (
  echo [X] %DI_PYW% does not exist. Run run.bat first.
  pause
  goto :eof
)

rem Paths are passed through environment variables, so folder names with ' or spaces are fine.
powershell -NoProfile -Command ^
  "Get-ChildItem -LiteralPath $env:DI_DIR -Recurse -File | Unblock-File;" ^
  "$lnk = Join-Path ([Environment]::GetFolderPath('Startup')) 'DynamicIsland.lnk';" ^
  "$s = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk);" ^
  "$s.TargetPath = $env:DI_PYW;" ^
  "$q = [char]34; $s.Arguments = $q + (Join-Path $env:DI_DIR 'island.py') + $q + ' --startup';" ^
  "$s.WorkingDirectory = $env:DI_DIR;" ^
  "$s.Description = 'Dynamic Island';" ^
  "$s.Save()"
if errorlevel 1 (
  echo [X] Could not create the Startup shortcut.
  pause
  goto :eof
)

echo.
echo Done. The Dynamic Island will now start silently every time you log in,
echo without any "open file" prompt.
echo To undo, run autostart-off.bat. If you move this folder, run this file again.
echo.
pause
