# Spectra AI Migration Plan: Monorepo to Polyrepo

This document outlines the detailed migration plan for converting the Spectra AI monorepo into a polyrepo structure with the following repositories:

1. **spectra-web**: Frontend application (Vercel deployment)
2. **spectra-api**: Backend API (Railway deployment)  
3. **spectra-core**: Shared libraries and AI modules
4. **spectra-infra**: Infrastructure and deployment configurations
5. **spectra-backup_core**: Backup for experimental code and manual review items

## A. Repository Health Assessment

### Frontend (spectra-web)
- **Technology**: React, TypeScript, Vite, Tailwind CSS
- **Status**: Appears functional with modern dependencies
- **Components**: Chat interface, API client
- **Build system**: Vite with TypeScript

### Backend (spectra-api)
- **Technology**: FastAPI, Python
- **Status**: Functional with comprehensive AI provider support (OpenAI, Anthropic, Ollama)
- **APIs**: Chat endpoint, model management, status endpoints
- **Structure**: Main FastAPI app in `main.py`, Vercel-specific handler in `api/index.py`

### Core Features
- Dynamic model selection
- Hot-reloading personality system
- Multi-provider AI integration (OpenAI, Claude, Ollama)
- Structured logging

## B. Migration Strategy

### 1. Backup & Preparation
- Create full repository clone as backup
- Create safety branch for work

### 2. Repository Split Strategy
We'll use git filter-repo to preserve history where valuable, and copy files when history preservation is less important or would be confusing.

### 3. Detailed Migration Steps
For each repository:
1. Create clean repository structure
2. Migrate relevant files
3. Add required configuration
4. Set up build and deployment
5. Verify functionality

## C. Repository Details

### spectra-web
**Files to migrate:**
- `frontend/*` → Root of spectra-web
- Update dependencies to use Next.js 14 (upgrade from Vite)
- Create app router structure from components
- Preserve API client functionality with updates for Next.js

**Configuration:**
- `package.json` (updated for Next.js)
- `tsconfig.json` (updated for Next.js)
- `tailwind.config.js` (migrated)
- `vercel.json` (updated for Next.js)
- `.env.example` (created with API URL configuration)

### spectra-api
**Files to migrate:**
- `main.py` → `app/main.py`
- `api/index.py` → Reference for Vercel-specific code
- `tests/` → `tests/`
- `spectra_prompt.md` → `app/prompts/spectra_prompt.md`
- `requirements.txt` → Updated for FastAPI, uvicorn, etc.

**Configuration:**
- `pyproject.toml` (created)
- `Dockerfile` (created)
- `railway.toml` (migrated)
- `.env.example` (created with required variables)
- `start.sh` (updated for uvicorn)

### spectra-core
**Packages to create:**
- `packages/ai-core/` - AI provider interfaces, clients
- `packages/ts-utils/` - TypeScript utilities for chat and API

**Configuration:**
- Package-specific `package.json` files
- `README.md` with usage instructions
- TypeScript types for shared interfaces

### spectra-infra
**Files to create:**
- GitHub Actions workflows
- Deployment templates
- Docker Compose for local development

### spectra-backup_core
**Files to migrate:**
- Any non-essential or experimental code
- Legacy/deprecated components
- Potentially problematic code that needs manual review

## D. Migration Execution Plan

1. Create local directories for each new repository
2. Extract content with history where appropriate
3. Configure each repository for its specific platform
4. Test building and running locally
5. Create health report
6. Push to GitHub repositories

## E. Post-Migration Tasks

1. Verify all repositories can build independently
2. Test local development workflow
3. Verify deployment configurations
4. Document migration results and any manual steps required
5. Create migration completion report

This migration will ensure each component is properly isolated, deployable, and maintainable, while preserving essential functionality and history.
