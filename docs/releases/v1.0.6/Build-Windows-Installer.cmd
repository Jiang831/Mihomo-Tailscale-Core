@echo off
setlocal
if "%~1"=="" goto unified
if /i "%~1"=="--package-only" goto unified
if /i "%~1"=="--help" goto unified
rem Historical candidate commands retain their original flags.
python -B "%~dp0packaging\windows\build_installer.py" %*
exit /b %ERRORLEVEL%
:unified
python -B "%~dp0packaging\windows\build_unified.py" %*
exit /b %ERRORLEVEL%
