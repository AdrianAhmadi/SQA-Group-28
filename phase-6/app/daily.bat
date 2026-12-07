
@echo off
setlocal
cd /d "%~dp0"

echo ========================================
echo       Games Distribution System
echo              DAILY RUN
echo ========================================
echo.

REM Check required tools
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

where git >nul 2>&1
if errorlevel 1 (
    echo ERROR: Git not found.
    goto :error
)

REM Create initial data folder
if not exist "data\initial" mkdir "data\initial"

REM Save original data files from Git on first run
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
copy /y "data\initial\availablegames.txt" "data\availablegames.txt" >nul
copy /y "data\initial\gamescollection.txt" "data\gamescollection.txt" >nul

if errorlevel 1 goto :error

REM Create Daily directories
if not exist "runs\daily\session_transactions" mkdir "runs\daily\session_transactions"
if not exist "runs\daily\session_inputs" mkdir "runs\daily\session_inputs"
if not exist "runs\daily\output" mkdir "runs\daily\output"
if not exist "target\classes" mkdir "target\classes"

REM Compile C++ Front End
echo Compiling C++ Front End...
g++ -std=c++17 main.cpp FrontEnd.cpp FileManager.cpp -o distribution-system.exe
if errorlevel 1 goto :error

REM Compile Java Back End
echo Compiling Java Back End...
javac -d target\classes src\main\java\Backend.java
if errorlevel 1 goto :error

REM Clear previous Daily session files
del /q "runs\daily\session_transactions\*.atf" 2>nul
del /q "runs\daily\session_inputs\*.in" 2>nul
del /q "runs\daily\merged_daily_transactions.atf" 2>nul

REM Run each Front End transaction session
for %%S in (login_success sell_success buy_success addcredit_success refund_success) do (
    echo.
    echo Running session: %%S

    copy /y "tests\inputs\%%S.in" "runs\daily\session_inputs\%%S.in" >nul
    if errorlevel 1 goto :error

    distribution-system.exe data\currentaccounts.txt data\availablegames.txt data\gamescollection.txt runs\daily\session_transactions\%%S.atf < "runs\daily\session_inputs\%%S.in"
    if errorlevel 1 goto :error

    if not exist "runs\daily\session_transactions\%%S.atf" (
        echo ERROR: Transaction file for %%S was not created.
        goto :error
    )
)

REM Merge Daily Transaction Files
echo.
echo Merging Daily Transaction Files...
copy /b "runs\daily\session_transactions\login_success.atf"+"runs\daily\session_transactions\sell_success.atf"+"runs\daily\session_transactions\buy_success.atf"+"runs\daily\session_transactions\addcredit_success.atf"+"runs\daily\session_transactions\refund_success.atf" "runs\daily\merged_daily_transactions.atf" >nul
if errorlevel 1 goto :error

REM Copy merged transactions to Back End input
copy /y "runs\daily\merged_daily_transactions.atf" transout.atf >nul
if errorlevel 1 goto :error

REM Run Java Back End
echo.
echo Running Java Back End...
java -cp target\classes Backend
if errorlevel 1 goto :error

REM Save Daily output files
echo.
echo Saving Daily output files...
copy /y data\currentaccounts.txt runs\daily\output\currentaccounts.txt >nul
copy /y data\availablegames.txt runs\daily\output\availablegames.txt >nul
copy /y data\gamescollection.txt runs\daily\output\gamescollection.txt >nul

echo.
echo ========================================
echo          DAILY RUN COMPLETED
echo ========================================
echo.
echo Session transactions: runs\daily\session_transactions\
echo Merged transactions:  runs\daily\merged_daily_transactions.atf
echo Daily output files:   runs\daily\output\
echo.
pause
exit /b 0

:error
echo.
echo ========================================
echo             DAILY RUN FAILED
echo ========================================
echo.
pause
exit /b 1