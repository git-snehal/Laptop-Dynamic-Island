@echo off
setlocal
cd /d "%~dp0"
title Dynamic Island
echo Starting Dynamic Island...
echo Folder: %cd%
echo.

rem --- Files downloaded from the internet are "blocked" by Windows, which makes it
rem --- ask for permission every time they are opened. Unblock this folder once.
set "DI_DIR=%cd%"
powershell -NoProfile -Command "Get-ChildItem -LiteralPath $env:DI_DIR -Recurse -File | Unblock-File" 2>nul

rem --- find a Python launcher (py or python) ---
set "PYEXE="
where py     >nul 2>nul && set "PYEXE=py"
if not defined PYEXE where python >nul 2>nul && set "PYEXE=python"

if not defined PYEXE (
  echo [X] Python was not found on this PC.
  echo     Install Python 3.10+ from https://python.org/downloads
  echo     and tick "Add python.exe to PATH".
  echo.
  pause
  goto :eof
)

rem --- a private environment in .venv keeps the island's packages separate ---
if not exist ".venv\Scripts\python.exe" (
  echo Creating a private Python environment in .venv ...
  %PYEXE% -m venv .venv
  if errorlevel 1 (
    echo [X] Could not create .venv
    pause
    goto :eof
  )
)
set "VPY=.venv\Scripts\python.exe"

rem --- install packages only when the requirement files changed ---
copy /b requirements.txt+requirements-optional.txt ".venv\req.now" >nul
fc /b ".venv\req.now" ".venv\req.done" >nul 2>nul
if errorlevel 1 (
  echo Installing packages, this only happens the first time ...
  "%VPY%" -m pip install -q --disable-pip-version-check -r requirements.txt
  if errorlevel 1 (
    echo [X] Installing the required packages failed.
    pause
    goto :eof
  )
  rem Optional parts: now-playing + cover art + Bluetooth switch (each installed separately).
  for /f "eol=# tokens=*" %%p in (requirements-optional.txt) do "%VPY%" -m pip install -q --disable-pip-version-check %%p 2>nul
  copy /y ".venv\req.now" ".venv\req.done" >nul
)

"%VPY%" island.py
if errorlevel 1 pause
