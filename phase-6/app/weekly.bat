
@echo off
setlocal
cd /d "%~dp0"

echo ========================================
echo       Games Distribution System
echo              WEEKLY RUN
echo ========================================

echo.
echo =============== DAY 1 ===============
call daily.bat weekly\day1 yes login_success - - - - no
if errorlevel 1 goto :error

echo.
echo =============== DAY 2 ===============
call daily.bat weekly\day2 no sell_success - - - - no
if errorlevel 1 goto :error

echo.
echo =============== DAY 3 ===============
call daily.bat weekly\day3 no buy_success - - - - no
if errorlevel 1 goto :error

echo.
echo =============== DAY 4 ===============
call daily.bat weekly\day4 no addcredit_success - - - - no
if errorlevel 1 goto :error

echo.
echo =============== DAY 5 ===============
call daily.bat weekly\day5 no refund_success - - - - no
if errorlevel 1 goto :error

echo.
echo ========================================
echo         WEEKLY RUN COMPLETED
echo ========================================
echo.
echo Outputs saved under runs\weekly\
pause
exit /b 0

:error
echo.
echo WEEKLY RUN FAILED.
pause
exit /b 1