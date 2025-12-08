<#
.SYNOPSIS
    Starts the Hyper-V Manager application.

.DESCRIPTION
    This script starts the Flask backend server for Hyper-V Manager.
    It checks for Python installation, verifies dependencies, and launches the application.

.EXAMPLE
    .\start.ps1
#>

param(
    [Parameter(HelpMessage = "Port number for the Flask server")]
    [int]$Port = 5000,
    
    [Parameter(HelpMessage = "Skip dependency check")]
    [switch]$SkipDependencyCheck
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# Display banner
Write-Host ""
Write-Host "╔════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║      Hyper-V Manager - Starting       ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Find Python executable
function Find-Python {
    $pythonCommands = @('python', 'python3', 'py')
    
    foreach ($cmd in $pythonCommands) {
        $found = Get-Command $cmd -ErrorAction SilentlyContinue
        if ($found -and $found.Source -notlike "*WindowsApps*") {
            return $cmd
        }
    }
    
    # Search in common installation paths
    $pythonPaths = @(
        "$env:LOCALAPPDATA\Programs\Python\Python*\python.exe",
        "$env:ProgramFiles\Python*\python.exe",
        "C:\Python*\python.exe"
    )
    
    foreach ($pathPattern in $pythonPaths) {
        $found = Get-ChildItem -Path $pathPattern -ErrorAction SilentlyContinue | 
                 Select-Object -First 1
        if ($found) {
            return $found.FullName
        }
    }
    
    return $null
}

# Main execution
try {
    # Check for Python
    Write-Host "[1/4] Checking for Python..." -ForegroundColor Yellow
    $pythonCmd = Find-Python
    
    if (-not $pythonCmd) {
        throw "Python not found. Please install Python 3.8+ from https://www.python.org/downloads/"
    }
    
    # Get Python version
    $pythonVersion = & $pythonCmd --version 2>&1
    Write-Host "      ✓ Found: $pythonVersion" -ForegroundColor Green
    
    # Navigate to backend directory
    $backendPath = Join-Path $PSScriptRoot "backend"
    if (-not (Test-Path $backendPath)) {
        throw "Backend directory not found: $backendPath"
    }
    
    Push-Location $backendPath
    
    # Check/Install dependencies
    if (-not $SkipDependencyCheck) {
        Write-Host "[2/4] Checking dependencies..." -ForegroundColor Yellow
        
        $requirementsFile = Join-Path $backendPath "requirements.txt"
        if (Test-Path $requirementsFile) {
            Write-Host "      Installing/Updating packages..." -ForegroundColor Gray
            & $pythonCmd -m pip install -q -r requirements.txt
            
            if ($LASTEXITCODE -eq 0) {
                Write-Host "      ✓ Dependencies ready" -ForegroundColor Green
            }
            else {
                Write-Warning "Some dependencies may not have installed correctly"
            }
        }
    }
    else {
        Write-Host "[2/4] Skipping dependency check" -ForegroundColor Gray
    }
    
    # Check for Hyper-V
    Write-Host "[3/4] Checking Hyper-V..." -ForegroundColor Yellow
    $hyperv = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -ErrorAction SilentlyContinue
    if ($hyperv -and $hyperv.State -eq 'Enabled') {
        Write-Host "      ✓ Hyper-V is enabled" -ForegroundColor Green
    }
    else {
        Write-Warning "Hyper-V may not be enabled. Some features may not work."
    }
    
    # Start the application
    Write-Host "[4/4] Starting application..." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
    Write-Host "  Server starting on: http://localhost:$Port" -ForegroundColor Green
    Write-Host "  Press CTRL+C to stop the server" -ForegroundColor Yellow
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
    Write-Host ""
    
    # Start Flask server
    & $pythonCmd app.py
}
catch {
    Write-Host ""
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    exit 1
}
finally {
    Pop-Location
}
