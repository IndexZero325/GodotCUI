@echo off
setlocal
rem Build the GDExtension with the portable MinGW-w64 toolchain in %USERPROFILE%\tools\mingw64.
rem Usage: build.bat [editor|template_release|template_debug]

set "TARGET=%~1"
if "%TARGET%"=="" set "TARGET=editor"

set "MINGW_BIN=%USERPROFILE%\tools\mingw64\bin"
if not exist "%MINGW_BIN%\g++.exe" (
	echo [ERROR] MinGW-w64 not found at %MINGW_BIN%
	exit /b 1
)

set "PATH=%MINGW_BIN%;%PATH%"
rem The Capy shell exports MSYS2 values that point godot-cpp at a non-existent /ucrt64 toolchain.
set "MINGW_PREFIX="
set "MSYSTEM="

cd /d "%~dp0"
echo Building target=%TARGET% ...
python -m SCons platform=windows target=%TARGET% arch=x86_64 use_mingw=yes -j%NUMBER_OF_PROCESSORS%
exit /b %ERRORLEVEL%
