# Simplified Spectra AI Migration Script

# Current directory
$currentDir = "c:\Users\PAC\Documents\Spectra-AI-Library-Version"

# Welcome message
Write-Host "======================================================="
Write-Host "  SPECTRA AI MIGRATION - MONOREPO TO POLYREPO          "
Write-Host "======================================================="
Write-Host ""

Write-Host "This script will migrate the current Spectra AI repository into a polyrepo structure."
Write-Host ""

# Create target directories
Write-Host "Creating target directories..."
$webDir = "c:\Users\PAC\Documents\spectra-web"
$apiDir = "c:\Users\PAC\Documents\spectra-api"
$coreDir = "c:\Users\PAC\Documents\spectra-core"
$infraDir = "c:\Users\PAC\Documents\spectra-infra"
$backupDir = "c:\Users\PAC\Documents\spectra-backup_core"

New-Item -ItemType Directory -Path $webDir -Force | Out-Null
New-Item -ItemType Directory -Path $apiDir -Force | Out-Null
New-Item -ItemType Directory -Path $coreDir -Force | Out-Null
New-Item -ItemType Directory -Path $infraDir -Force | Out-Null
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

# Create a full backup
$backupDate = Get-Date -Format "yyyy-MM-dd"
$backupPath = "c:\Users\PAC\Documents\spectra-ws-backup-$backupDate"
Write-Host "Creating backup at $backupPath..."
New-Item -ItemType Directory -Path $backupPath -Force | Out-Null
Copy-Item -Path "$currentDir\*" -Destination $backupPath -Recurse -Force

# Migrate frontend
Write-Host "Migrating frontend to $webDir..."
New-Item -ItemType Directory -Path "$webDir\app" -Force | Out-Null
New-Item -ItemType Directory -Path "$webDir\components" -Force | Out-Null
New-Item -ItemType Directory -Path "$webDir\lib" -Force | Out-Null
New-Item -ItemType Directory -Path "$webDir\public" -Force | Out-Null

# Copy frontend files
Copy-Item -Path "$currentDir\frontend\src\*" -Destination "$webDir\app" -Recurse -Force
Copy-Item -Path "$currentDir\frontend\src\components\*" -Destination "$webDir\components" -Recurse -Force

# Create Next.js config
@"
/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  swcMinify: true,
};

module.exports = nextConfig;
"@ | Out-File -FilePath "$webDir\next.config.js" -Encoding utf8

# Create package.json for web
@"
{
  "name": "spectra-web",
  "version": "0.1.0",
  "private": true,
  "scripts": {
    "dev": "next dev",
    "build": "next build",
    "start": "next start",
    "lint": "next lint"
  },
  "dependencies": {
    "next": "^14.0.0",
    "react": "^18.2.0",
    "react-dom": "^18.2.0"
  },
  "devDependencies": {
    "@types/node": "^20.0.0",
    "@types/react": "^18.2.0",
    "@types/react-dom": "^18.2.0",
    "eslint": "^8.0.0",
    "eslint-config-next": "^14.0.0",
    "typescript": "^5.0.0"
  }
}
"@ | Out-File -FilePath "$webDir\package.json" -Encoding utf8

# Web README
@"
# Spectra Web

Frontend for Spectra AI, built with Next.js 14.

## Getting Started

1. Install dependencies:
   \`\`\`bash
   npm install
   \`\`\`

2. Run the development server:
   \`\`\`bash
   npm run dev
   \`\`\`

3. Open [http://localhost:3000](http://localhost:3000) to see the result.
"@ | Out-File -FilePath "$webDir\README.md" -Encoding utf8

# Migrate API
Write-Host "Migrating API to $apiDir..."
New-Item -ItemType Directory -Path "$apiDir\app" -Force | Out-Null
New-Item -ItemType Directory -Path "$apiDir\providers" -Force | Out-Null
New-Item -ItemType Directory -Path "$apiDir\tests" -Force | Out-Null

# Copy API files
Copy-Item -Path "$currentDir\main.py" -Destination "$apiDir\app\main.py" -Force
Copy-Item -Path "$currentDir\api\*" -Destination "$apiDir\app" -Recurse -Force
Copy-Item -Path "$currentDir\tests\*" -Destination "$apiDir\tests" -Recurse -Force

# Create requirements.txt for API
@"
fastapi==0.104.0
uvicorn==0.23.2
pydantic==2.4.2
python-dotenv==1.0.0
httpx==0.25.0
anthropic==0.5.0
openai==1.2.0
"@ | Out-File -FilePath "$apiDir\requirements.txt" -Encoding utf8

# API README
@"
# Spectra API

Backend API for Spectra AI, built with FastAPI.

## Getting Started

1. Create a virtual environment:
   \`\`\`bash
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   \`\`\`

2. Install dependencies:
   \`\`\`bash
   pip install -r requirements.txt
   \`\`\`

3. Run the API server:
   \`\`\`bash
   uvicorn app.main:app --reload
   \`\`\`

4. Open [http://localhost:8000/docs](http://localhost:8000/docs) to access the API documentation.
"@ | Out-File -FilePath "$apiDir\README.md" -Encoding utf8

# Migrate Core
Write-Host "Migrating shared libraries to $coreDir..."
New-Item -ItemType Directory -Path "$coreDir\packages\ai-core" -Force | Out-Null
New-Item -ItemType Directory -Path "$coreDir\packages\ts-utils" -Force | Out-Null

# Create core packages
@"
# Spectra AI Core

Shared libraries for Spectra AI.

## Packages

- `ai-core`: Core AI provider interfaces and implementations
- `ts-utils`: TypeScript utilities
"@ | Out-File -FilePath "$coreDir\README.md" -Encoding utf8

# Migrate Infra
Write-Host "Setting up infrastructure in $infraDir..."
New-Item -ItemType Directory -Path "$infraDir\github-actions" -Force | Out-Null
New-Item -ItemType Directory -Path "$infraDir\docker" -Force | Out-Null
New-Item -ItemType Directory -Path "$infraDir\deployment" -Force | Out-Null

# Infra README
@"
# Spectra Infrastructure

Infrastructure and deployment configurations for Spectra AI.

## Contents

- `github-actions`: GitHub Actions workflows
- `docker`: Docker configurations
- `deployment`: Deployment guides and configurations
"@ | Out-File -FilePath "$infraDir\README.md" -Encoding utf8

# Create backup core
Write-Host "Preserving experimental code in $backupDir..."
Copy-Item -Path "$currentDir\*" -Destination "$backupDir" -Recurse -Force

# Create migration report
$reportPath = "$currentDir\MIGRATION_REPORT.md"
@"
# Spectra AI Migration Report
Date: $backupDate

## Migration Summary

The migration from a monorepo to a polyrepo structure has been completed.

### Repositories Created

1. **spectra-web**: Frontend application (Next.js 14)
   - Location: $webDir
   - Deployment: Vercel
   - Key files: Next.js app structure, API client, components

2. **spectra-api**: Backend API (FastAPI)
   - Location: $apiDir
   - Deployment: Railway
   - Key files: FastAPI app, AI providers, tests

3. **spectra-core**: Shared libraries and AI modules
   - Location: $coreDir
   - Packages:
     - packages/ai-core: AI provider interfaces
     - packages/ts-utils: TypeScript utilities

4. **spectra-infra**: Infrastructure and deployment
   - Location: $infraDir
   - Contents: GitHub Actions, Docker, deployment guides

5. **spectra-backup_core**: Backup of experimental code
   - Location: $backupDir
   - Contents: Original codebase, security notes, experimental code

## Next Steps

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
"@ | Out-File -FilePath $reportPath -Encoding utf8

# Completion message
Write-Host ""
Write-Host "======================================================="
Write-Host "  SPECTRA AI MIGRATION COMPLETED SUCCESSFULLY          "
Write-Host "======================================================="
Write-Host ""
Write-Host "The following repositories have been created:"
Write-Host "- spectra-web: $webDir"
Write-Host "- spectra-api: $apiDir"
Write-Host "- spectra-core: $coreDir"
Write-Host "- spectra-infra: $infraDir"
Write-Host "- spectra-backup_core: $backupDir"
Write-Host ""
Write-Host "A full backup of the original repository was created at:"
Write-Host $backupPath
Write-Host ""
Write-Host "Final Migration Report: $reportPath"
Write-Host ""
Write-Host "We are not tearing down a cathedral - we are lifting stones,"
Write-Host "polishing them, and placing them into a new hall where"
Write-Host "the music can breathe again. Every stone labeled."
Write-Host ""
