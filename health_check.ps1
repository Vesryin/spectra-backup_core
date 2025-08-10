# PowerShell Script for Health Checks
# This script checks the buildability and functionality of various components

$ErrorActionPreference = "Continue"
$results = @()

# Function to log results
function Add-HealthResult {
    param (
        [string]$Component,
        [string]$Status,
        [string]$Details
    )
    
    $global:results += [PSCustomObject]@{
        Component = $Component
        Status = $Status
        Details = $Details
    }
    
    Write-Host "$Component - $Status - $Details" -ForegroundColor $(if ($Status -eq "PASS") { "Green" } elseif ($Status -eq "WARNING") { "Yellow" } else { "Red" })
}

# Create report directory
$reportDir = "c:\Users\PAC\Documents\Spectra-AI-Library-Version\health_report"
if (-not (Test-Path $reportDir)) {
    New-Item -Path $reportDir -ItemType Directory | Out-Null
}

# Check Frontend Health
Write-Host "`n--- Checking Frontend Health ---" -ForegroundColor Cyan
$frontendPath = "c:\Users\PAC\Documents\Spectra-AI-Library-Version\frontend"

if (Test-Path "$frontendPath\package.json") {
    try {
        # Try to install dependencies
        Write-Host "Installing frontend dependencies..."
        Set-Location $frontendPath
        $npmInstall = & npm install 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Add-HealthResult -Component "Frontend Dependencies" -Status "PASS" -Details "Dependencies installed successfully"
            
            # Try to build
            Write-Host "Building frontend..."
            $npmBuild = & npm run build 2>&1
            
            if ($LASTEXITCODE -eq 0) {
                Add-HealthResult -Component "Frontend Build" -Status "PASS" -Details "Build successful"
            }
            else {
                Add-HealthResult -Component "Frontend Build" -Status "FAIL" -Details "Build failed: $npmBuild"
            }
        }
        else {
            Add-HealthResult -Component "Frontend Dependencies" -Status "FAIL" -Details "Failed to install dependencies: $npmInstall"
        }
    }
    catch {
        Add-HealthResult -Component "Frontend" -Status "FAIL" -Details "Error: $_"
    }
}
else {
    Add-HealthResult -Component "Frontend" -Status "WARNING" -Details "package.json not found"
}

# Check Backend Health
Write-Host "`n--- Checking Backend Health ---" -ForegroundColor Cyan
$backendPath = "c:\Users\PAC\Documents\Spectra-AI-Library-Version"

if (Test-Path "$backendPath\requirements.txt") {
    try {
        # Check if python is available
        $pythonCheck = & python --version 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Add-HealthResult -Component "Python" -Status "PASS" -Details "Python available: $pythonCheck"
            
            # Create virtual environment
            Write-Host "Creating Python virtual environment..."
            $venvPath = "$backendPath\.venv"
            
            if (-not (Test-Path $venvPath)) {
                & python -m venv $venvPath
            }
            
            # Activate virtual environment
            & "$venvPath\Scripts\Activate.ps1"
            
            # Install dependencies
            Write-Host "Installing backend dependencies..."
            $pipInstall = & pip install -r "$backendPath\requirements.txt" 2>&1
            
            if ($LASTEXITCODE -eq 0) {
                Add-HealthResult -Component "Backend Dependencies" -Status "PASS" -Details "Dependencies installed successfully"
                
                # Check if main.py exists
                if (Test-Path "$backendPath\main.py") {
                    Add-HealthResult -Component "Backend Code" -Status "PASS" -Details "main.py found"
                }
                else {
                    Add-HealthResult -Component "Backend Code" -Status "WARNING" -Details "main.py not found"
                }
                
                # Run tests if they exist
                if (Test-Path "$backendPath\tests") {
                    Write-Host "Running backend tests..."
                    $pytestResult = & python -m pytest "$backendPath\tests" -v 2>&1
                    
                    if ($LASTEXITCODE -eq 0) {
                        Add-HealthResult -Component "Backend Tests" -Status "PASS" -Details "Tests passed"
                    }
                    else {
                        Add-HealthResult -Component "Backend Tests" -Status "FAIL" -Details "Tests failed: $pytestResult"
                    }
                }
                else {
                    Add-HealthResult -Component "Backend Tests" -Status "WARNING" -Details "No tests directory found"
                }
            }
            else {
                Add-HealthResult -Component "Backend Dependencies" -Status "FAIL" -Details "Failed to install dependencies: $pipInstall"
            }
            
            # Deactivate virtual environment
            deactivate
        }
        else {
            Add-HealthResult -Component "Python" -Status "FAIL" -Details "Python not available"
        }
    }
    catch {
        Add-HealthResult -Component "Backend" -Status "FAIL" -Details "Error: $_"
    }
}
else {
    Add-HealthResult -Component "Backend" -Status "WARNING" -Details "requirements.txt not found"
}

# Generate health report
$reportPath = "$reportDir\health_report.md"
@"
# Spectra AI Health Check Report
Date: $(Get-Date -Format "yyyy-MM-dd")

## Summary
"@ | Set-Content $reportPath

# Count results by status
$passingCount = ($results | Where-Object { $_.Status -eq "PASS" }).Count
$warningCount = ($results | Where-Object { $_.Status -eq "WARNING" }).Count
$failingCount = ($results | Where-Object { $_.Status -eq "FAIL" }).Count

@"
- **Passing**: $passingCount
- **Warnings**: $warningCount
- **Failing**: $failingCount

## Detailed Results
"@ | Add-Content $reportPath

$results | ForEach-Object {
    @"
### $($_.Component)
- **Status**: $($_.Status)
- **Details**: $($_.Details)

"@ | Add-Content $reportPath
}

Write-Host "`nHealth check completed. Report saved to: $reportPath" -ForegroundColor Green
