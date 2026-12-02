@echo off
cd /d "%~dp0"
py -3 --version >nul 2>&1
if not errorlevel 1 (
  py -3 tools\serve_preview.py --port 0 --iphone --open
  goto done
)
python --version >nul 2>&1
if not errorlevel 1 (
  python tools\serve_preview.py --port 0 --iphone --open
  goto done
)
echo Python 3 is needed. See EASY-START.txt.
echo Open START-HERE.html to view the screenshots immediately.
:done
pause
