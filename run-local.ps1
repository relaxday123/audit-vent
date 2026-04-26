<#
Run backend locally using values from .env.
Usage: Open PowerShell in the repo root and run: .\run-local.ps1
#>

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$envFile = Join-Path $scriptDir '.env'

if (Test-Path $envFile) {
    Get-Content $envFile | ForEach-Object {
        $line = $_.Trim()
        if ($line -and -not $line.StartsWith('#')) {
            $parts = $line -split '=', 2
            if ($parts.Count -eq 2) {
                $name = $parts[0].Trim()
                $value = $parts[1].Trim().Trim('"')
                Write-Host "Setting env $name"
                Set-Item -Path "Env:$name" -Value $value
            }
        }
    }
} else {
    Write-Host ".env not found at $envFile. Copy .env.example to .env and fill values." -ForegroundColor Yellow
}

$Env:SPRING_PROFILES_ACTIVE = 'local'

Set-Location -Path (Join-Path $scriptDir 'backend')
Write-Host "Starting backend (profile=$Env:SPRING_PROFILES_ACTIVE) ..."
mvn spring-boot:run
