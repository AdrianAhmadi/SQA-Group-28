
@echo off
setlocal EnableDelayedExpansion
cd /d "%~dp0"

REM Default standalone Daily run
set "RUN_NAME=daily"
set "RESET_DATA=yes"
set "SESSIONS=login_success sell_success buy_success addcredit_success refund_success"
set "PAUSE_AT_END=yes"

REM arguments used by weekly:
REM daily.bat RUN_NAME RESET SESSION1 SESSION2 SESSION3 SESSION4 SESSION5 PAUSE
if not "%~1"=="" (
    set "RUN_NAME=%~1"
    set "RESET_DATA=%~2"
    set "SESSIONS=%~3 %~4 %~5 %~6 %~7"
    set "PAUSE_AT_END=%~8"
)

echo ========================================
echo       Games Distribution System
echo              DAILY RUN
echo ========================================
echo.

REM Check required tools, needed to run
where g++ >nul 2>&1
if errorlevel 1 (
    echo ERROR: g++ not found. Check that C:\msys64\ucrt64\bin is in PATH.
    goto :error
)

where javac >nul 2>&1
if errorlevel 1 (
    echo ERROR: javac not found.
    goto :error
)

where java >nul 2>&1
if errorlevel 1 (
    echo ERROR: java not found.
    goto :error
)

REM Reset data only when requested
if /i "%RESET_DATA%"=="yes" (
    where git >nul 2>&1
    if errorlevel 1 (
        echo ERROR: Git not found.
        goto :error
    )

    if not exist "data\initial" mkdir "data\initial"

    REM Save original data files on the first run to prevent test runs from permanently changing them.
    if not exist "data\initial\currentaccounts.txt" (
        echo Saving original current accounts...
        git show HEAD:phase-6/app/data/currentaccounts.txt > "data\initial\currentaccounts.txt"
        if errorlevel 1 goto :error
    )

    if not exist "data\initial\availablegames.txt" (
        echo Saving original available games...
        git show HEAD:phase-6/app/data/availablegames.txt > "data\initial\availablegames.txt"
        if errorlevel 1 goto :error
    )

    if not exist "data\initial\gamescollection.txt" (
        echo Saving original games collection...
        git show HEAD:phase-6/app/data/gamescollection.txt > "data\initial\gamescollection.txt"
        if errorlevel 1 goto :error
    )

    REM Restore original data before Daily run
    echo Restoring original data files...

    copy /y "data\initial\currentaccounts.txt" "data\currentaccounts.txt" >nul
    if errorlevel 1 goto :error

    copy /y "data\initial\availablegames.txt" "data\availablegames.txt" >nul
    if errorlevel 1 goto :error

    copy /y "data\initial\gamescollection.txt" "data\gamescollection.txt" >nul
    if errorlevel 1 goto :error
)

REM Create Daily directories
if not exist "runs\%RUN_NAME%\session_transactions" mkdir "runs\%RUN_NAME%\session_transactions"
if not exist "runs\%RUN_NAME%\session_inputs" mkdir "runs\%RUN_NAME%\session_inputs"
if not exist "runs\%RUN_NAME%\output" mkdir "runs\%RUN_NAME%\output"
if not exist "target\classes" mkdir "target\classes"

REM Compile C++ Front End
echo Compiling C++ Front End...
g++ -std=c++17 main.cpp FrontEnd.cpp FileManager.cpp -o distribution-system.exe
if errorlevel 1 goto :error

REM Compile Java Back End
echo Compiling Java Back End...
javac -d target\classes src\main\java\Backend.java
if errorlevel 1 goto :error

REM Clear previous files for this run
del /q "runs\%RUN_NAME%\session_transactions\*.atf" 2>nul
del /q "runs\%RUN_NAME%\session_inputs\*.in" 2>nul
del /q "runs\%RUN_NAME%\merged_daily_transactions.atf" 2>nul

REM Run each Front End transaction session
for %%S in (%SESSIONS%) do (
    if not "%%S"=="-" (
        echo.
        echo Running session: %%S

        if not exist "tests\inputs\%%S.in" (
            echo ERROR: Input file %%S.in not found.
            goto :error
        )

        copy /y "tests\inputs\%%S.in" "runs\%RUN_NAME%\session_inputs\%%S.in" >nul
        if errorlevel 1 goto :error

        distribution-system.exe data\currentaccounts.txt data\availablegames.txt data\gamescollection.txt runs\%RUN_NAME%\session_transactions\%%S.atf < "runs\%RUN_NAME%\session_inputs\%%S.in"
        if errorlevel 1 goto :error

        if not exist "runs\%RUN_NAME%\session_transactions\%%S.atf" (
            echo ERROR: Transaction file for %%S was not created.
            goto :error
        )
    )
)

REM Merge Daily Transaction Files
echo.
echo Merging Daily Transaction Files...

type nul > "runs\%RUN_NAME%\merged_daily_transactions.atf"
if errorlevel 1 goto :error

for %%S in (%SESSIONS%) do (
    if not "%%S"=="-" (
        type "runs\%RUN_NAME%\session_transactions\%%S.atf" >> "runs\%RUN_NAME%\merged_daily_transactions.atf"
        if errorlevel 1 goto :error
    )
)

REM Copy merged transactions to Back End input
copy /y "runs\%RUN_NAME%\merged_daily_transactions.atf" transout.atf >nul
if errorlevel 1 goto :error

REM Run Java Back End
echo.
echo Running Java Back End...
java -cp target\classes Backend
if errorlevel 1 goto :error

REM Save Daily output files
echo.
echo Saving Daily output files...

copy /y data\currentaccounts.txt "runs\%RUN_NAME%\output\currentaccounts.txt" >nul
if errorlevel 1 goto :error

copy /y data\availablegames.txt "runs\%RUN_NAME%\output\availablegames.txt" >nul
if errorlevel 1 goto :error

copy /y data\gamescollection.txt "runs\%RUN_NAME%\output\gamescollection.txt" >nul
if errorlevel 1 goto :error

echo.
echo ========================================
echo          DAILY RUN COMPLETED
echo ========================================
echo.
echo Run files: runs\%RUN_NAME%\
echo.

if /i "%PAUSE_AT_END%"=="yes" pause
exit /b 0

:error
echo.
echo ========================================
echo             DAILY RUN FAILED
echo ========================================
echo.

if /i "%PAUSE_AT_END%"=="yes" pause
exit /b 1
