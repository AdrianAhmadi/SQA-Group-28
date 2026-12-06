
@echo off
setlocal

cd /d "%~dp0"

echo ========================================
echo    Games Distribution System
echo ========================================
echo.

REM Check for C++ compiler
where g++ >nul 2>&1
if errorlevel 1 (
    echo ERROR: g++ is not installed or not in PATH.
    pause
    exit /b 1
)

REM Check for Java compiler
where javac >nul 2>&1
if errorlevel 1 (
    echo ERROR: Java JDK is not installed or javac is not in PATH.
    pause
    exit /b 1
)

REM Create Java output directory
if not exist target\classes mkdir target\classes

REM Compile C++ frontend
echo Compiling C++ frontend...

g++ -std=c++17 main.cpp FrontEnd.cpp FileManager.cpp -o distribution-system.exe

if errorlevel 1 (
    echo ERROR: C++ compilation failed.
    pause
    exit /b 1
)

REM Compile Java backend directly (no Maven)
echo.
echo Compiling Java backend...

javac -d target\classes src\main\java\Backend.java

if errorlevel 1 (
    echo ERROR: Java compilation failed.
    pause
    exit /b 1
)

REM Run C++ frontend
echo.
echo Starting command-line application...
echo.
echo Enter your commands below.
echo When finished, press Ctrl+Z and Enter.
echo.

distribution-system.exe data\currentaccounts.txt data\availablegames.txt data\gamescollection.txt transout.atf

REM Run Java backend
echo.
echo Processing transactions with Java backend...

java -cp target\classes Backend

if errorlevel 1 (
    echo ERROR: Backend execution failed.
    pause
    exit /b 1
)

echo.
echo Application finished successfully.
pause

endlocal
