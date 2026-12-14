@echo off
setlocal enabledelayedexpansion
title VODKA profiling capture

rem Records a Tracy trace of a running profiling build and exports the zone
rem statistics as CSV. The runtime gathers nothing until this connects.

set "SECONDS=@@CAPTURE_SECONDS@@"
set "HERE=%~dp0"
set "TRACE=%HERE%capture.tracy"
set "CSV=%HERE%zones.csv"

set "CAPTURE="
for %%F in (capture.exe tracy-capture.exe) do (
  if exist "%HERE%%%F" if not defined CAPTURE set "CAPTURE=%HERE%%%F"
)
set "EXPORT="
for %%F in (csvexport.exe tracy-csvexport.exe) do (
  if exist "%HERE%%%F" if not defined EXPORT set "EXPORT=%HERE%%%F"
)

if not defined CAPTURE (
  echo ERROR: capture.exe is missing. See README-profiling.txt.
  pause
  exit /b 1
)

echo.
echo  VODKA profiling capture
echo  =======================
echo.
echo  1. Start the game with the vodka.exe in THIS folder and play until
echo     you are in the world, moving around - not in a menu or a loading
echo     screen.
echo  2. Come back here and press a key. Recording lasts %SECONDS% seconds.
echo  3. Go back to the game and keep playing until this window says it is
echo     done. Do not alt-tab away while it records.
echo.
pause

if exist "%TRACE%" del /q "%TRACE%"
echo.
echo  Recording for %SECONDS% seconds...
"%CAPTURE%" -a 127.0.0.1 -o "%TRACE%" -s %SECONDS% -f
if errorlevel 1 (
  echo.
  echo  ERROR: could not record. The usual causes:
  echo    - the game is not running, or is not the vodka.exe from this folder
  echo    - that vodka.exe is a normal build, without profiling
  pause
  exit /b 1
)

if not defined EXPORT (
  echo.
  echo  Recorded "%TRACE%", but csvexport.exe is missing, so no CSV was made.
  pause
  exit /b 1
)

echo.
echo  Exporting the zone statistics...
"%EXPORT%" -e "%TRACE%" > "%CSV%"
if errorlevel 1 (
  echo  ERROR: the export failed.
  pause
  exit /b 1
)

echo.
echo  Done. Send this file:
echo.
echo      %CSV%
echo.
echo  (The larger %TRACE% is only needed if asked for.)
echo.
pause
