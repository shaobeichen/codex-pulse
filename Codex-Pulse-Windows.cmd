@echo off
setlocal
cd /d "%~dp0"
where py >nul 2>nul
if errorlevel 1 goto python
py -3 windows\app.py
goto done
:python
python windows\app.py
:done
if errorlevel 1 (
  echo Install Python 3.10+ with Tk and Node.js 22. See README.md.
  pause
)
