# E-Commerce Analytics Database - MySQL Setup Script (PowerShell)

Write-Host ""
Write-Host "=========================================" -ForegroundColor Green
Write-Host "E-Commerce Analytics Database Setup" -ForegroundColor Green
Write-Host "MySQL Version" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""

# Configuration
$mysqlPaths = @(
    "C:\Program Files\MySQL\MySQL Server 8.0\bin",
    "C:\Program Files\MySQL\MySQL Server 8.1\bin",
    "C:\Program Files\MySQL\MySQL Server 8.2\bin",
    "C:\MySQL\bin"
)

$dbName = "ecommerce_analytics"
$dbUser = "root"

# Check for MySQL installation
Write-Host "Checking for MySQL installation..." -ForegroundColor Cyan

$foundPath = $null
foreach ($path in $mysqlPaths) {
    if (Test-Path "$path\mysql.exe") {
        $foundPath = $path
        Write-Host "✓ Found MySQL at: $path" -ForegroundColor Green
        break
    }
}

if (-not $foundPath) {
    Write-Host ""
    Write-Host "✗ MySQL not found!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please install MySQL first:" -ForegroundColor Yellow
    Write-Host "  1. Download from: https://dev.mysql.com/downloads/mysql/" -ForegroundColor White
    Write-Host "  2. Install MySQL 8.0 or higher" -ForegroundColor White
    Write-Host "  3. Run this script again" -ForegroundColor White
    Write-Host ""
    Write-Host "Or use MySQL Workbench (GUI) - see MYSQL_README.md" -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

Write-Host ""

# Run setup
Write-Host "Running setup script..." -ForegroundColor Cyan
Write-Host "You will be prompted for your MySQL root password." -ForegroundColor Yellow
Write-Host ""

$setupFile = "setup.sql"
& "$foundPath\mysql" -u $dbUser -p < $setupFile

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "✗ Setup failed!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Common issues:" -ForegroundColor Yellow
    Write-Host "  - Wrong password" -ForegroundColor White
    Write-Host "  - MySQL service not running" -ForegroundColor White
    Write-Host "  - Permission denied" -ForegroundColor White
    Write-Host ""
    Write-Host "Try using MySQL Workbench instead - see MYSQL_README.md" -ForegroundColor Cyan
    Write-Host ""
    exit 1
}

Write-Host ""
Write-Host "=========================================" -ForegroundColor Green
Write-Host "Setup Complete! 🎉" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Your E-Commerce Analytics Database is ready!" -ForegroundColor White
Write-Host ""
Write-Host "Quick Commands:" -ForegroundColor Yellow
Write-Host ""
Write-Host "  Connect to database:" -ForegroundColor Cyan
Write-Host "    `"$foundPath\mysql`" -u $dbUser -p $dbName" -ForegroundColor White
Write-Host ""
Write-Host "  Run sample queries:" -ForegroundColor Cyan
Write-Host "    `"$foundPath\mysql`" -u $dbUser -p $dbName < queries\01_customer_analytics.sql" -ForegroundColor White
Write-Host ""
Write-Host "  Update customer metrics:" -ForegroundColor Cyan
Write-Host "    `"$foundPath\mysql`" -u $dbUser -p $dbName -e `"CALL update_all_customer_ltv();`"" -ForegroundColor White
Write-Host ""
Write-Host "Or use MySQL Workbench for a graphical interface!" -ForegroundColor Cyan
Write-Host ""
Write-Host "Documentation:" -ForegroundColor Yellow
Write-Host "  - MYSQL_README.md - MySQL-specific guide" -ForegroundColor White
Write-Host "  - ../GETTING_STARTED.md - General guide" -ForegroundColor White
Write-Host ""
