@echo off
REM E-Commerce Analytics Database - MySQL Setup Script (Windows)

echo.
echo =========================================
echo E-Commerce Analytics Database Setup
echo MySQL Version
echo =========================================
echo.

REM Set MySQL path (adjust if needed)
set MYSQL_PATH=C:\Program Files\MySQL\MySQL Server 8.0\bin
set DB_NAME=ecommerce_analytics
set DB_USER=root

REM Check if MySQL exists
if not exist "%MYSQL_PATH%\mysql.exe" (
    echo ERROR: MySQL not found at %MYSQL_PATH%
    echo.
    echo Please install MySQL first:
    echo   1. Download from: https://dev.mysql.com/downloads/mysql/
    echo   2. Install MySQL 8.0 or higher
    echo   3. Update the path in this script if needed
    echo.
    echo Or use MySQL Workbench - see MYSQL_README.md
    echo.
    pause
    exit /b 1
)

echo Found MySQL at: %MYSQL_PATH%
echo.

REM Run setup
echo Running setup script...
echo You will be prompted for your MySQL root password.
echo.
"%MYSQL_PATH%\mysql" -u %DB_USER% -p < setup.sql

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo [ERROR] Setup failed!
    echo.
    echo Common issues:
    echo   - Wrong password
    echo   - MySQL service not running
    echo   - Permission denied
    echo.
    pause
    exit /b 1
)

echo.
echo =========================================
echo Setup Complete!
echo =========================================
echo.
echo Your E-Commerce Analytics Database is ready!
echo.
echo Quick Commands:
echo   Connect: "%MYSQL_PATH%\mysql" -u %DB_USER% -p %DB_NAME%
echo   Queries: "%MYSQL_PATH%\mysql" -u %DB_USER% -p %DB_NAME% ^< queries\01_customer_analytics.sql
echo.
echo Or use MySQL Workbench for a graphical interface.
echo.
echo See MYSQL_README.md for more information.
echo.
pause
