# Backup Core Migration Script for Spectra AI
# Migrating experimental and unclassified code to spectra-backup_core repository

# Log function
function Write-Migration {
    param (
        [string]$Message,
        [string]$Type = "INFO"
    )
    
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logMessage = "[$timestamp] [$Type] $Message"
    
    # Output to console
    switch ($Type) {
        "INFO" { Write-Host $logMessage -ForegroundColor White }
        "SUCCESS" { Write-Host $logMessage -ForegroundColor Green }
        "WARNING" { Write-Host $logMessage -ForegroundColor Yellow }
        "ERROR" { Write-Host $logMessage -ForegroundColor Red }
        default { Write-Host $logMessage }
    }
    
    # Append to migration log
    Add-Content -Path "c:\Users\PAC\Documents\Spectra-AI-Library-Version\migration.log" -Value $logMessage
}

# Source and destination paths
$sourceDir = "c:\Users\PAC\Documents\Spectra-AI-Library-Version"
$destDir = "c:\Users\PAC\Documents\spectra-backup_core"

# Ensure destination directory exists
if (-not (Test-Path $destDir)) {
    New-Item -Path $destDir -ItemType Directory -Force | Out-Null
    Write-Migration "Created destination directory: $destDir" "SUCCESS"
}

# Create backup subdirectories
$subdirs = @(
    "experimental",
    "legacy_code",
    "docs",
    "security"
)

foreach ($dir in $subdirs) {
    if (-not (Test-Path "$destDir\$dir")) {
        New-Item -Path "$destDir\$dir" -ItemType Directory -Force | Out-Null
        Write-Migration "Created $dir directory" "SUCCESS"
    }
}

# Find potential secrets in the codebase
Write-Migration "Scanning for potential secrets in the codebase..." "INFO"

$secretPatterns = @(
    "API_KEY",
    "SECRET",
    "TOKEN",
    "PRIVATE_KEY",
    "DB_PASSWORD",
    "PASSWORD",
    "DATABASE_URL"
)

$secretFindings = @()

try {
    foreach ($pattern in $secretPatterns) {
        $findings = Get-ChildItem -Path $sourceDir -Recurse -File |
            Where-Object { $_.Extension -in @(".py", ".js", ".ts", ".tsx", ".jsx", ".md", ".txt", ".env", ".json", ".yml", ".yaml") } |
            Select-String -Pattern $pattern -ErrorAction SilentlyContinue
        
        if ($findings) {
            foreach ($finding in $findings) {
                $secretFindings += [PSCustomObject]@{
                    File = $finding.Path
                    Line = $finding.LineNumber
                    Pattern = $pattern
                    Content = $finding.Line.Trim()
                }
            }
        }
    }
    
    # Create security report
    if ($secretFindings.Count -gt 0) {
        $securityReportContent = @"
# Security Findings Report
Date: $(Get-Date -Format "yyyy-MM-dd")

## Potential Secrets Found

The following potential secrets were found in the codebase. These should be removed and rotated.

| File | Line | Pattern | Content |
|------|------|---------|---------|
"@
        
        foreach ($finding in $secretFindings) {
            # Redact actual secrets if found
            $redactedContent = $finding.Content -replace '["'']([A-Za-z0-9+/=_\-]{8,})["'']', '"[REDACTED]"'
            $securityReportContent += "`n| $($finding.File) | $($finding.Line) | $($finding.Pattern) | $redactedContent |"
        }
        
        $securityReportContent += @"

## Action Required

1. Remove all hardcoded secrets from the codebase
2. Rotate any exposed secrets
3. Use environment variables for all sensitive values
4. Add proper .env.example files to each repository
"@

        Set-Content -Path "$destDir\security\SECURE_ASSET_NOTES.md" -Value $securityReportContent
        Write-Migration "Created security report at security/SECURE_ASSET_NOTES.md" "SUCCESS"
    }
    else {
        Write-Migration "No secrets found in the codebase" "SUCCESS"
    }
}
catch {
    Write-Migration "Error during security scan: $_" "ERROR"
}

# Copy all remaining files to backup repository
Write-Migration "Copying remaining files to backup repository..." "INFO"

try {
    # Create directory for original codebase
    if (-not (Test-Path "$destDir\original_codebase")) {
        New-Item -Path "$destDir\original_codebase" -ItemType Directory -Force | Out-Null
        Write-Migration "Created original_codebase directory" "SUCCESS"
    }
    
    # Copy files, excluding directories that we've already migrated
    # and large directories like node_modules, .git, etc.
    $excludeDirs = @(
        ".git",
        ".github",
        "node_modules",
        "venv",
        ".venv",
        "__pycache__",
        "dist",
        ".next",
        "build",
        "coverage"
    )
    
    # Create exclude pattern for robocopy
    $excludePattern = $excludeDirs -join " "
    
    # Use robocopy for efficient copy with exclusions
    $robocopyArgs = @(
        $sourceDir,
        "$destDir\original_codebase",
        "/E",  # Copy subdirectories, including empty ones
        "/XD", $excludePattern,  # Exclude directories
        "/XF", "*.pyc", "*.pyo", "*.pyd", "*.so", "*.dll", "*.exe",  # Exclude file types
        "/R:1",  # Retry count
        "/W:1",  # Wait time between retries
        "/NFL",  # No file list - don't log file names
        "/NDL"   # No directory list - don't log directory names
    )
    
    # Start robocopy process
    $process = Start-Process -FilePath "robocopy" -ArgumentList $robocopyArgs -NoNewWindow -PassThru -Wait
    
    # Check robocopy exit code (note: robocopy uses non-standard exit codes)
    # Exit codes 0-7 are considered successful
    if ($process.ExitCode -lt 8) {
        Write-Migration "Successfully copied original codebase to backup repository" "SUCCESS"
    }
    else {
        Write-Migration "Robocopy encountered issues (exit code: $($process.ExitCode))" "WARNING"
    }
}
catch {
    Write-Migration "Error during file copy: $_" "ERROR"
    Write-Migration "Falling back to PowerShell Copy-Item..." "WARNING"
    
    try {
        # Simple copy with PowerShell as fallback
        Get-ChildItem -Path $sourceDir -Exclude @(".git", "node_modules", "venv", ".venv") | 
            Copy-Item -Destination "$destDir\original_codebase" -Recurse -Force
        Write-Migration "Fallback copy completed" "SUCCESS"
    }
    catch {
        Write-Migration "Fallback copy also failed: $_" "ERROR"
    }
}

# Create README.md for the repository
$readmeContent = @"
# Spectra Backup Core

This repository contains experimental and legacy code from the original Spectra AI project.

## Contents

- **experimental/**: Experimental features and code that may be useful for future development
- **legacy_code/**: Legacy code that was replaced or deprecated
- **docs/**: Documentation from the original project
- **security/**: Security notes and findings
- **original_codebase/**: Full backup of the original codebase

## Purpose

This repository serves as a backup and reference for code that was not immediately migrated to the new polyrepo structure. It may contain:

- Experimental features that need further development
- Legacy code that may be useful for reference
- Code with potential security issues that need review
- Documentation and notes from the original project

## Security Notes

Please review the [SECURE_ASSET_NOTES.md](./security/SECURE_ASSET_NOTES.md) file for any security findings and required actions.

## Migration Notes

This repository was created as part of the migration from the original monorepo to a polyrepo structure.
The following repositories now contain the active codebase:

- [spectra-web](https://github.com/Vesryin/spectra-web): Frontend application
- [spectra-api](https://github.com/Vesryin/spectra-api): Backend API
- [spectra-core](https://github.com/Vesryin/spectra-core): Shared libraries and AI modules
- [spectra-infra](https://github.com/Vesryin/spectra-infra): Infrastructure and deployment

## License

All rights reserved. This is a private project.
"@
Set-Content -Path "$destDir\README.md" -Value $readmeContent
Write-Migration "Created README.md" "SUCCESS"

# Create .gitignore file
$gitignoreContent = @"
# Node
node_modules/
.npm
npm-debug.log*

# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
venv/
ENV/
.venv/

# Build outputs
dist/
build/
*.egg-info/

# Misc
.DS_Store
.idea/
.vscode/
*.swp
*.swo

# Keep .gitignore more permissive for the backup repository
# to ensure we capture everything
"@
Set-Content -Path "$destDir\.gitignore" -Value $gitignoreContent
Write-Migration "Created .gitignore" "SUCCESS"

Write-Migration "Backup core migration completed successfully" "SUCCESS"
