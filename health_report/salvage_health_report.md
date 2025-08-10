# Spectra AI Salvage Health Report
Date: August 10, 2025

## Environment Issues
- **npm**: Not available in the current environment
- **Python**: Not available in the current environment

These issues prevent automatic testing of buildability but don't impact the migration plan itself. We'll proceed with file migration and document setup steps for each repository.

## Component Analysis

### Frontend (spectra-web)
- **Technology**: React, TypeScript, Vite
- **File Structure**: Standard React application with components and API client
- **Dependencies**: Modern React v19, Tailwind CSS v4, Vite v7
- **Health**: Files present, code looks well-structured
- **Migration Plan**: Convert to Next.js 14 with App Router structure

### Backend (spectra-api)
- **Technology**: FastAPI, Python with multi-provider AI support
- **File Structure**: Main FastAPI app in root, with vercel-specific handler in api/
- **Dependencies**: FastAPI, uvicorn, various AI provider SDKs
- **Health**: Files present, code looks well-structured
- **Migration Plan**: Move to app/ directory structure with proper module separation

### Shared Code (spectra-core)
- **Status**: No dedicated shared code packages currently exist
- **Migration Plan**: Extract AI provider interfaces and shared types into dedicated packages

### Infrastructure (spectra-infra)
- **Status**: Basic deployment files exist (railway.toml, vercel.json)
- **Migration Plan**: Create proper infrastructure repo with deployment templates and CI/CD configs

## Migration Recommendations

1. **File Migration**: Copy files to preserve content without worrying about build issues
2. **Structure Improvement**: Create proper modular structure in each new repo
3. **Configuration**: Add proper build and deployment configs for each repo
4. **Documentation**: Include comprehensive README files for each repo

## Files to Move

### spectra-web
- frontend/**/* → src/
- Update for Next.js structure

### spectra-api
- main.py → app/main.py
- api/ → reference for Vercel deployment
- tests/ → tests/
- spectra_prompt.md → app/prompts/

### spectra-core
- Extract AI provider interfaces from main.py
- Extract TypeScript types from frontend

### spectra-infra
- railway.toml
- vercel.json
- Add GitHub Actions workflows

### spectra-backup_core
- Any experimental or non-essential code
- Flagged security issues
