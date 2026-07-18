@echo off
setlocal
REM ============================================================================
REM   LocalCoinSwap profile prototype  -  double-click this file to run it.
REM
REM   What it does: opens the profile page in its own browser window with the
REM   name changed to whatever you set. The change survives refresh.
REM
REM   IMPORTANT: this only changes what YOU see in this window, on THIS PC.
REM   It does NOT change the real website or what anyone else sees. It's for
REM   screenshots / demos, not for changing the live site.
REM
REM   TO CHANGE THE TEXT / PROFILE:  open injector.ps1 and edit the top lines
REM        $URL / $OLD / $NEW  (target page, its real name, and the new text).
REM ============================================================================

REM --- locate Chrome, or fall back to Edge ---
set "BROWSER="
if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" set "BROWSER=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if not defined BROWSER if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" set "BROWSER=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
if not defined BROWSER if exist "%LocalAppData%\Google\Chrome\Application\chrome.exe" set "BROWSER=%LocalAppData%\Google\Chrome\Application\chrome.exe"
if not defined BROWSER if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" set "BROWSER=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if not defined BROWSER if exist "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe" set "BROWSER=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"

if not defined BROWSER (
  echo.
  echo   Could not find Google Chrome or Microsoft Edge.
  echo   Please install Google Chrome, then run this again.
  echo.
  pause
  exit /b 1
)

REM --- open an isolated, debuggable browser window (blank; the helper drives it) ---
start "" "%BROWSER%" --user-data-dir="%~dp0profile" --no-first-run --no-default-browser-check --remote-debugging-port=9222 --remote-allow-origins=* "about:blank"

REM --- start the helper that rewrites the page (keeps the text changed on refresh) ---
start "" /min powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0injector.ps1"

endlocal
