# InvenAudit Full Stack Demo Launcher
# This script starts the full InvenAudit stack: Backend + Mobile Web + All Services

param(
    [ValidateSet("up", "down", "logs", "restart", "clean")]
    [string]$Command = "up",

    [switch]$Build,
    [switch]$NoCache
)

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$rootDir = if ($scriptPath) { $scriptPath } else { Get-Location }

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "     InvenAudit Full Stack Demo Launcher" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host ""

function Show-Usage {
    Write-Host "Usage: .\run-demo.ps1 [command] [options]" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Commands:" -ForegroundColor Green
    Write-Host "  up       - Start all services (default)" -ForegroundColor White
    Write-Host "  down     - Stop all services" -ForegroundColor White
    Write-Host "  logs     - Show container logs" -ForegroundColor White
    Write-Host "  restart  - Restart all services" -ForegroundColor White
    Write-Host "  clean    - Remove all containers and volumes" -ForegroundColor White
    Write-Host ""
    Write-Host "Examples:" -ForegroundColor Cyan
    Write-Host "  .\run-demo.ps1                  # Start demo" -ForegroundColor Gray
    Write-Host "  .\run-demo.ps1 -Build           # Rebuild and start" -ForegroundColor Gray
    Write-Host "  .\run-demo.ps1 logs             # Show logs" -ForegroundColor Gray
    Write-Host "  .\run-demo.ps1 down             # Stop services" -ForegroundColor Gray
}

function Start-Stack {
    param([bool]$BuildImages = $false)

    Write-Host "Starting InvenAudit stack..." -ForegroundColor Green

    $env:APP_JWT_SECRET = "my-demo-secret-key-change-in-production-at-least-256-bits-long-for-hs256"

    if ($BuildImages) {
        $buildArgs = if ($NoCache) { "--build --no-cache" } else { "--build" }
        Write-Host "Building Docker images (this may take 5-10 minutes)..." -ForegroundColor Yellow
        & docker-compose -f "$rootDir/docker-compose.yml" up -d $buildArgs
    } else {
        & docker-compose -f "$rootDir/docker-compose.yml" up -d
    }

    Write-Host ""
    Write-Host "[OK] Stack started successfully!" -ForegroundColor Green
    Write-Host ""
    Show-Access-Info
}

function Stop-Stack {
    Write-Host "Stopping InvenAudit stack..." -ForegroundColor Yellow
    & docker-compose -f "$rootDir/docker-compose.yml" down
    Write-Host "[OK] Stack stopped." -ForegroundColor Green
}

function Show-Logs {
    & docker-compose -f "$rootDir/docker-compose.yml" logs -f
}

function Restart-Stack {
    Write-Host "Restarting InvenAudit stack..." -ForegroundColor Yellow
    & docker-compose -f "$rootDir/docker-compose.yml" restart
    Write-Host "[OK] Stack restarted." -ForegroundColor Green
    Write-Host ""
    Show-Access-Info
}

function Clean-Stack {
    Write-Host "WARNING: This will delete all containers and volumes (data loss)!" -ForegroundColor Red
    $confirm = Read-Host "Type 'yes' to confirm"
    if ($confirm -eq "yes") {
        & docker-compose -f "$rootDir/docker-compose.yml" down -v
        Write-Host "[OK] Stack cleaned." -ForegroundColor Green
    } else {
        Write-Host "Cancelled." -ForegroundColor Yellow
    }
}

function Show-Access-Info {
    Write-Host "==========================================================" -ForegroundColor Cyan
    Write-Host "Access the application:" -ForegroundColor Green
    Write-Host ""
    Write-Host "  Backend API:        http://localhost:8080/api/v1" -ForegroundColor White
    Write-Host "  Swagger UI:         http://localhost:8080/swagger-ui.html" -ForegroundColor White
    Write-Host "  PostgreSQL:         localhost:5432 (user: invenaudit)" -ForegroundColor White
    Write-Host "  RabbitMQ:           http://localhost:15672 (guest/guest)" -ForegroundColor White
    Write-Host ""
    Write-Host "Run Flutter Mobile App (in another terminal):" -ForegroundColor Green
    Write-Host "  cd mobile" -ForegroundColor White
    Write-Host "  flutter run -d web" -ForegroundColor White
    Write-Host "  Then open: http://localhost:55432" -ForegroundColor White
    Write-Host ""
    Write-Host "Demo Accounts:" -ForegroundColor Green
    Write-Host "  Admin:       admin / admin123" -ForegroundColor White
    Write-Host "  Warehouse:   warehouse / wh123" -ForegroundColor White
    Write-Host "  Auditor:     auditor / audit123" -ForegroundColor White
    Write-Host "  Accountant:  accountant / acc123" -ForegroundColor White
    Write-Host "  Sales:       sales / sales123" -ForegroundColor White
    Write-Host ""
    Write-Host "Useful Commands:" -ForegroundColor Green
    Write-Host "  View logs:   .\run-demo.ps1 logs" -ForegroundColor Gray
    Write-Host "  Restart:     .\run-demo.ps1 restart" -ForegroundColor Gray
    Write-Host "  Stop:        .\run-demo.ps1 down" -ForegroundColor Gray
    Write-Host "==========================================================" -ForegroundColor Cyan
}

# Check if docker and docker-compose are available
try {
    $dockerVersion = docker --version
    $composeVersion = docker-compose --version
} catch {
    Write-Host "Error: Docker or docker-compose not found!" -ForegroundColor Red
    Write-Host "Please install Docker Desktop from https://www.docker.com/products/docker-desktop" -ForegroundColor Yellow
    exit 1
}

# Execute command
switch ($Command) {
    "up" {
        Start-Stack -BuildImages $Build
    }
    "down" {
        Stop-Stack
    }
    "logs" {
        Show-Logs
    }
    "restart" {
        Restart-Stack
    }
    "clean" {
        Clean-Stack
    }
    default {
        Show-Usage
    }
}
