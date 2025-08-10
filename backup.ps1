# PowerShell backup script for Spectra AI repository

# Create backup timestamp
$timestamp = Get-Date -Format "yyyy-MM-dd"
$backupDir = "spectra-ws-backup-$timestamp"

# Create backup directory
Write-Host "Creating backup directory: $backupDir" -ForegroundColor Cyan
New-Item -Path "c:\Users\PAC\Documents\$backupDir" -ItemType Directory -Force | Out-Null

# Copy all files from the source repository
Write-Host "Copying repository files..." -ForegroundColor Cyan
Copy-Item -Path "c:\Users\PAC\Documents\Spectra-AI-Library-Version\*" -Destination "c:\Users\PAC\Documents\$backupDir" -Recurse -Force

Write-Host "Backup completed successfully!" -ForegroundColor Green
Write-Host "Backup location: c:\Users\PAC\Documents\$backupDir" -ForegroundColor Yellow
