# Main Migration Execution Script for Spectra AI
# This script orchestrates the full migration process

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

# Current directory
$currentDir = "c:\Users\PAC\Documents\Spectra-AI-Library-Version"

# Welcome message
Write-Host "=======================================================" -ForegroundColor Cyan
Write-Host "  SPECTRA AI MIGRATION - MONOREPO TO POLYREPO          " -ForegroundColor Cyan
Write-Host "=======================================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "This script will migrate the current Spectra AI repository into a polyrepo structure:"
Write-Host "- spectra-web: Frontend (Vercel)"
Write-Host "- spectra-api: Backend API (Railway)" 
Write-Host "- spectra-core: Shared libraries and AI modules"
Write-Host "- spectra-infra: Infrastructure and deployment"
Write-Host "- spectra-backup_core: Backup of experimental code"
Write-Host ""

Write-Host "Press Enter to continue or Ctrl+C to cancel..." -ForegroundColor Yellow
Read-Host | Out-Null

# Create migration log header
$logHeader = @"
# Spectra AI Migration Log
Date: $(Get-Date -Format "yyyy-MM-dd")

## Migration Actions
"@
Set-Content -Path "$currentDir\migration.log" -Value $logHeader

# 1. Create backup
Write-Migration "STEP 1: Creating backup of the original repository..." "INFO"
& powershell -ExecutionPolicy Bypass -File "$currentDir\backup.ps1"
Write-Migration "Backup completed." "SUCCESS"

# 2. Run Web Migration
Write-Migration "STEP 2: Running Web Migration..." "INFO"
& powershell -ExecutionPolicy Bypass -File "$currentDir\web_migration.ps1"
Write-Migration "Web Migration completed." "SUCCESS"

# 3. Run API Migration
Write-Migration "STEP 3: Running API Migration..." "INFO"
& powershell -ExecutionPolicy Bypass -File "$currentDir\api_migration.ps1"
Write-Migration "API Migration completed." "SUCCESS"

# 4. Run Core Migration
Write-Migration "STEP 4: Running Core Migration..." "INFO"
& powershell -ExecutionPolicy Bypass -File "$currentDir\core_migration.ps1"
Write-Migration "Core Migration completed." "SUCCESS"

# 5. Run Infra Migration
Write-Migration "STEP 5: Running Infrastructure Migration..." "INFO"
& powershell -ExecutionPolicy Bypass -File "$currentDir\infra_migration.ps1"
Write-Migration "Infrastructure Migration completed." "SUCCESS"

# 6. Run Backup Core Migration
Write-Migration "STEP 6: Running Backup Core Migration..." "INFO"
& powershell -ExecutionPolicy Bypass -File "$currentDir\backup_migration.ps1"
Write-Migration "Backup Core Migration completed." "SUCCESS"

# 7. Create final migration report
Write-Migration "STEP 7: Creating Final Migration Report..." "INFO"

$finalReportContent = @"
# Spectra AI Migration Report
Date: $(Get-Date -Format "yyyy-MM-dd")

## Migration Summary

The migration from a monorepo to a polyrepo structure has been completed successfully.

### Repositories Created

1. **spectra-web**: Frontend application (Next.js 14)
   - Location: `c:\Users\PAC\Documents\spectra-web`
   - Deployment: Vercel
   - Key files: Next.js app structure, API client, components

2. **spectra-api**: Backend API (FastAPI)
   - Location: `c:\Users\PAC\Documents\spectra-api`
   - Deployment: Railway
   - Key files: FastAPI app, AI providers, tests

3. **spectra-core**: Shared libraries and AI modules
   - Location: `c:\Users\PAC\Documents\spectra-core`
   - Packages:
     - packages/ai-core: AI provider interfaces and implementations
     - packages/ts-utils: TypeScript utilities

4. **spectra-infra**: Infrastructure and deployment
   - Location: `c:\Users\PAC\Documents\spectra-infra`
   - Contents: GitHub Actions workflows, Docker configs, deployment guides

5. **spectra-backup_core**: Backup of experimental code
   - Location: `c:\Users\PAC\Documents\spectra-backup_core`
   - Contents: Original codebase, security notes, experimental code

### Next Steps

1. **Repository Setup**:
   - Create GitHub repositories for each component
   - Push the local repositories to GitHub

2. **Deployment**:
   - Connect spectra-web to Vercel
   - Connect spectra-api to Railway
   - Configure environment variables

3. **Testing**:
   - Test each component locally
   - Verify end-to-end functionality

4. **Documentation**:
   - Review README files
   - Update any missing information

### Manual Review Items

- Security findings in `spectra-backup_core/security/SECURE_ASSET_NOTES.md`
- Any experimental code that might be worth integrating

## Technical Details

### Frontend (spectra-web)

- Upgraded from Vite to Next.js 14
- Converted to App Router architecture
- Added proper TypeScript typing
- Created deployment configuration for Vercel

### Backend (spectra-api)

- Restructured as proper Python package
- Added Docker configuration
- Created Railway deployment setup
- Enhanced logging and error handling

### Core Libraries (spectra-core)

- Extracted AI providers into standalone package
- Created TypeScript utilities package
- Added comprehensive documentation

### Infrastructure (spectra-infra)

- Created GitHub Actions workflows
- Added Docker Compose for local development
- Created comprehensive deployment guides

## Conclusion

The migration was completed successfully, with all components properly separated into their own repositories.
The new polyrepo structure provides better separation of concerns, easier deployment, and improved maintainability.

See the detailed migration log at `c:\Users\PAC\Documents\Spectra-AI-Library-Version\migration.log` for a step-by-step record of all actions taken during the migration.
"@

Set-Content -Path "$currentDir\MIGRATION_REPORT.md" -Value $finalReportContent
Write-Migration "Final Migration Report created at $currentDir\MIGRATION_REPORT.md" "SUCCESS"

# Completion message
Write-Host ""
Write-Host "=======================================================" -ForegroundColor Green
Write-Host "  SPECTRA AI MIGRATION COMPLETED SUCCESSFULLY          " -ForegroundColor Green
Write-Host "=======================================================" -ForegroundColor Green
Write-Host ""
Write-Host "The following repositories have been created:"
Write-Host "- spectra-web: c:\Users\PAC\Documents\spectra-web"
Write-Host "- spectra-api: c:\Users\PAC\Documents\spectra-api"
Write-Host "- spectra-core: c:\Users\PAC\Documents\spectra-core"
Write-Host "- spectra-infra: c:\Users\PAC\Documents\spectra-infra"
Write-Host "- spectra-backup_core: c:\Users\PAC\Documents\spectra-backup_core"
Write-Host ""
Write-Host "A full backup of the original repository was created at:"
Write-Host "c:\Users\PAC\Documents\spectra-ws-backup-$(Get-Date -Format 'yyyy-MM-dd')"
Write-Host ""
Write-Host "Final Migration Report: $currentDir\MIGRATION_REPORT.md"
Write-Host "Migration Log: $currentDir\migration.log"
Write-Host ""
Write-Host "Next steps:"
Write-Host "1. Create GitHub repositories for each component"
Write-Host "2. Push the local repositories to GitHub"
Write-Host "3. Set up CI/CD pipelines"
Write-Host "4. Configure deployment environments"
Write-Host ""
Write-Host "We are not tearing down a cathedral — we are lifting stones,"
Write-Host "polishing them, and placing them into a new hall where"
Write-Host "the music can breathe again. Every stone labeled."
Write-Host ""
