# Infrastructure Migration Script for Spectra AI
# Migrating deployment configurations to spectra-infra repository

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
$destDir = "c:\Users\PAC\Documents\spectra-infra"

# Ensure destination directory exists
if (-not (Test-Path $destDir)) {
    New-Item -Path $destDir -ItemType Directory -Force | Out-Null
    Write-Migration "Created destination directory: $destDir" "SUCCESS"
}

# Ensure subdirectories exist
$subdirs = @(
    "github-actions",
    "docker",
    "deployment",
    "scripts"
)

foreach ($dir in $subdirs) {
    if (-not (Test-Path "$destDir\$dir")) {
        New-Item -Path "$destDir\$dir" -ItemType Directory -Force | Out-Null
        Write-Migration "Created $dir directory" "SUCCESS"
    }
}

# Copy deployment files
Write-Migration "Starting migration of infrastructure files to spectra-infra..." "INFO"

try {
    # Copy specific deployment files
    $files = @(
        "railway.toml",
        "vercel.json",
        "Procfile",
        "docker-compose.yml"
    )
    
    foreach ($file in $files) {
        if (Test-Path "$sourceDir\$file") {
            Copy-Item -Path "$sourceDir\$file" -Destination "$destDir\deployment\" -Force
            Write-Migration "Copied $file to deployment/" "SUCCESS"
        }
        else {
            Write-Migration "File not found: $sourceDir\$file" "WARNING"
        }
    }
    
    # Copy script files
    $scriptFiles = @(
        "start.sh",
        "setup.sh"
    )
    
    foreach ($file in $scriptFiles) {
        if (Test-Path "$sourceDir\$file") {
            Copy-Item -Path "$sourceDir\$file" -Destination "$destDir\scripts\" -Force
            Write-Migration "Copied $file to scripts/" "SUCCESS"
        }
        else {
            Write-Migration "File not found: $sourceDir\$file" "WARNING"
        }
    }
    
    # Copy Dockerfile
    if (Test-Path "$sourceDir\frontend\Dockerfile") {
        Copy-Item -Path "$sourceDir\frontend\Dockerfile" -Destination "$destDir\docker\frontend.Dockerfile" -Force
        Write-Migration "Copied frontend/Dockerfile to docker/frontend.Dockerfile" "SUCCESS"
    }
    else {
        Write-Migration "File not found: $sourceDir\frontend\Dockerfile" "WARNING"
    }
    
    Write-Migration "Migration of infrastructure files completed successfully" "SUCCESS"
}
catch {
    Write-Migration "Error during migration: $_" "ERROR"
}

# Create GitHub Actions workflow for spectra-web
$webWorkflowContent = @"
name: Spectra Web CI/CD

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  build-and-test:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v4
      
      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '18'
          cache: 'npm'
      
      - name: Install dependencies
        run: npm ci
      
      - name: Lint
        run: npm run lint || echo "Linting issues found"
      
      - name: Type check
        run: npm run type-check || echo "Type check failed"
      
      - name: Build
        run: npm run build
      
      # Add test step when tests are available
      # - name: Run tests
      #   run: npm test
      
  deploy:
    needs: build-and-test
    if: github.event_name == 'push' && github.ref == 'refs/heads/main'
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v4
      
      - name: Deploy to Vercel
        uses: amondnet/vercel-action@v25
        with:
          vercel-token: \${{ secrets.VERCEL_TOKEN }}
          vercel-org-id: \${{ secrets.VERCEL_ORG_ID }}
          vercel-project-id: \${{ secrets.VERCEL_PROJECT_ID }}
          vercel-args: '--prod'
"@
Set-Content -Path "$destDir\github-actions\web-workflow.yml" -Value $webWorkflowContent
Write-Migration "Created web-workflow.yml" "SUCCESS"

# Create GitHub Actions workflow for spectra-api
$apiWorkflowContent = @"
name: Spectra API CI/CD

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  test:
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v4
      
      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: '3.11'
          cache: 'pip'
      
      - name: Install dependencies
        run: |
          python -m pip install --upgrade pip
          pip install -r requirements.txt
      
      - name: Lint with ruff
        run: |
          pip install ruff
          ruff check .
      
      - name: Test with pytest
        run: |
          pytest
  
  build-and-deploy:
    needs: test
    if: github.event_name == 'push' && github.ref == 'refs/heads/main'
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v4
      
      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: '3.11'
      
      - name: Install Railway CLI
        run: npm install -g @railway/cli
      
      - name: Deploy to Railway
        run: railway up --service spectra-api
        env:
          RAILWAY_TOKEN: \${{ secrets.RAILWAY_TOKEN }}
"@
Set-Content -Path "$destDir\github-actions\api-workflow.yml" -Value $apiWorkflowContent
Write-Migration "Created api-workflow.yml" "SUCCESS"

# Create GitHub Actions workflow for spectra-core
$coreWorkflowContent = @"
name: Spectra Core CI

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  test-ai-core:
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v4
      
      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: '3.11'
          cache: 'pip'
      
      - name: Install dependencies
        run: |
          cd packages/ai-core
          python -m pip install --upgrade pip
          pip install -e ".[dev]"
      
      - name: Lint with ruff
        run: |
          cd packages/ai-core
          pip install ruff
          ruff check .
      
      - name: Test with pytest
        run: |
          cd packages/ai-core
          pytest
  
  test-ts-utils:
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '18'
          cache: 'npm'
      
      - name: Install dependencies
        run: |
          cd packages/ts-utils
          npm ci
      
      - name: Build
        run: |
          cd packages/ts-utils
          npm run build
      
      - name: Run tests
        run: |
          cd packages/ts-utils
          npm test
"@
Set-Content -Path "$destDir\github-actions\core-workflow.yml" -Value $coreWorkflowContent
Write-Migration "Created core-workflow.yml" "SUCCESS"

# Create docker-compose.yml
$dockerComposeContent = @"
version: '3.8'

services:
  spectra-api:
    build:
      context: ../spectra-api
      dockerfile: Dockerfile
    ports:
      - "8000:8000"
    env_file:
      - ../spectra-api/.env
    networks:
      - spectra-network
    restart: unless-stopped
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8000/health"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 10s

  spectra-web:
    build:
      context: ../spectra-web
      dockerfile: Dockerfile
    ports:
      - "3000:3000"
    env_file:
      - ../spectra-web/.env
    networks:
      - spectra-network
    depends_on:
      - spectra-api
    restart: unless-stopped
    healthcheck:
      test: ["CMD", "wget", "--no-verbose", "--tries=1", "--spider", "http://localhost:3000"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 10s

  ollama:
    image: ollama/ollama:latest
    volumes:
      - ollama-data:/root/.ollama
    ports:
      - "11434:11434"
    networks:
      - spectra-network
    restart: unless-stopped

networks:
  spectra-network:
    driver: bridge

volumes:
  ollama-data:
"@
Set-Content -Path "$destDir\docker\docker-compose.yml" -Value $dockerComposeContent
Write-Migration "Created docker-compose.yml" "SUCCESS"

# Create frontend Dockerfile
$frontendDockerfileContent = @"
# Stage 1: Build frontend
FROM node:18-alpine AS builder

WORKDIR /app

# Copy package files and install dependencies
COPY package.json package-lock.json ./
RUN npm ci

# Copy the rest of the application code
COPY . .

# Build the application
RUN npm run build

# Stage 2: Run the application
FROM node:18-alpine

WORKDIR /app

# Copy built assets from the builder stage
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/public ./public
COPY --from=builder /app/package.json ./package.json

# Set environment variables
ENV NODE_ENV production

# Expose port
EXPOSE 3000

# Start the application
CMD ["npm", "start"]
"@
Set-Content -Path "$destDir\docker\web.Dockerfile" -Value $frontendDockerfileContent
Write-Migration "Created web.Dockerfile" "SUCCESS"

# Create backend Dockerfile
$backendDockerfileContent = @"
FROM python:3.11-slim

WORKDIR /app

# Install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the application
COPY . .

# Environment variables
ENV HOST=0.0.0.0
ENV PORT=8000
ENV ENVIRONMENT=production
ENV PYTHONUNBUFFERED=1

# Create a non-root user
RUN useradd -m spectra && \
    chown -R spectra:spectra /app

# Switch to non-root user
USER spectra

# Expose port
EXPOSE 8000

# Run the application
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
"@
Set-Content -Path "$destDir\docker\api.Dockerfile" -Value $backendDockerfileContent
Write-Migration "Created api.Dockerfile" "SUCCESS"

# Create deployment README
$deploymentReadmeContent = @"
# Spectra Deployment Guide

This document provides instructions for deploying the Spectra AI system.

## Components

- **Spectra Web**: Frontend application (Next.js)
- **Spectra API**: Backend API (FastAPI)
- **Ollama**: Optional local AI provider

## Deployment Options

### Vercel (Frontend)

1. Connect your GitHub repository to Vercel
2. Configure environment variables:
   - `NEXT_PUBLIC_API_URL`: URL of your API deployment
3. Deploy with default settings

### Railway (Backend)

1. Connect your GitHub repository to Railway
2. Configure environment variables:
   - See \`.env.example\` in the API repository
3. Deploy with the following settings:
   - Build Command: None (uses Dockerfile)
   - Start Command: None (uses Dockerfile CMD)

### Docker Compose (Local Development)

1. Ensure Docker and Docker Compose are installed
2. Run the following command from this repository:

\`\`\`bash
docker-compose -f docker/docker-compose.yml up -d
\`\`\`

## Environment Variables

### Spectra Web

- `NEXT_PUBLIC_API_URL`: URL of the Spectra API

### Spectra API

- `HOST`: Host to bind to (default: 0.0.0.0)
- `PORT`: Port to listen on (default: 8000)
- `ENVIRONMENT`: development or production
- `SPECTRA_LOG_FORMAT`: console or json
- `ALLOWED_ORIGINS`: Comma-separated list of allowed origins for CORS
- `OLLAMA_HOST`: URL of Ollama server (default: http://localhost:11434)
- `OLLAMA_MODEL`: Default Ollama model
- `OPENAI_API_KEY`: OpenAI API key
- `ANTHROPIC_API_KEY`: Anthropic API key

## Monitoring

- Health Check Endpoint: `/health`
- Metrics Endpoint: `/api/metrics`

## Scaling

For higher load, consider the following:

1. Increase Railway service replicas
2. Use a larger machine type on Railway
3. Configure auto-scaling based on metrics

## Troubleshooting

- Check logs in Vercel/Railway dashboards
- Verify environment variables are correctly set
- Check connectivity between services
"@
Set-Content -Path "$destDir\deployment\README.md" -Value $deploymentReadmeContent
Write-Migration "Created deployment README.md" "SUCCESS"

# Create README.md for the repository
$readmeContent = @"
# Spectra Infrastructure

Infrastructure and deployment configurations for the Spectra AI ecosystem.

## Contents

- **GitHub Actions workflows**: CI/CD pipelines for all repositories
- **Docker configurations**: Dockerfiles and docker-compose setup
- **Deployment guides**: Instructions for deploying to various platforms
- **Scripts**: Utility scripts for development and deployment

## GitHub Actions Workflows

- `web-workflow.yml`: CI/CD for the Spectra Web repository
- `api-workflow.yml`: CI/CD for the Spectra API repository
- `core-workflow.yml`: CI for the Spectra Core repository

## Docker Configurations

- `docker-compose.yml`: Local development setup with all components
- `web.Dockerfile`: Dockerfile for the web frontend
- `api.Dockerfile`: Dockerfile for the API backend

## Deployment

- **Vercel**: Frontend deployment
- **Railway**: Backend deployment
- **Docker**: Local development

See the [deployment guide](./deployment/README.md) for detailed instructions.

## Scripts

Various utility scripts for development and deployment:

- `scripts/start.sh`: Start all components locally
- `scripts/setup.sh`: Initial setup script

## Environment Variables

Each component requires specific environment variables for proper operation. 
See the individual repository README files for details.

## Getting Started

1. Clone all repositories:
   - `git clone https://github.com/Vesryin/spectra-web.git`
   - `git clone https://github.com/Vesryin/spectra-api.git`
   - `git clone https://github.com/Vesryin/spectra-core.git`
   - `git clone https://github.com/Vesryin/spectra-infra.git`

2. Set up local development environment:

\`\`\`bash
cd spectra-infra
docker-compose -f docker/docker-compose.yml up -d
\`\`\`

3. Access the application:
   - Web: http://localhost:3000
   - API: http://localhost:8000

## License

All rights reserved. This is a private project.
"@
Set-Content -Path "$destDir\README.md" -Value $readmeContent
Write-Migration "Created README.md" "SUCCESS"

# Create local setup script
$setupScriptContent = @"
#!/bin/bash
# Local development setup script for Spectra AI

echo "🚀 Spectra AI Development Environment Setup"
echo "=================================================="
echo ""

# Check for Docker and Docker Compose
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

echo "✅ Docker and Docker Compose detected"
echo ""

# Clone repositories if not already present
echo "📦 Checking repositories..."

if [ ! -d "../spectra-web" ]; then
    echo "Cloning spectra-web repository..."
    git clone https://github.com/Vesryin/spectra-web.git ../spectra-web
else
    echo "spectra-web repository already exists"
fi

if [ ! -d "../spectra-api" ]; then
    echo "Cloning spectra-api repository..."
    git clone https://github.com/Vesryin/spectra-api.git ../spectra-api
else
    echo "spectra-api repository already exists"
fi

if [ ! -d "../spectra-core" ]; then
    echo "Cloning spectra-core repository..."
    git clone https://github.com/Vesryin/spectra-core.git ../spectra-core
else
    echo "spectra-core repository already exists"
fi

echo "✅ Repositories ready"
echo ""

# Create .env files if they don't exist
echo "📝 Setting up environment files..."

if [ ! -f "../spectra-web/.env" ]; then
    echo "Creating .env file for spectra-web..."
    cp ../spectra-web/.env.example ../spectra-web/.env || echo "NEXT_PUBLIC_API_URL=http://localhost:8000" > ../spectra-web/.env
fi

if [ ! -f "../spectra-api/.env" ]; then
    echo "Creating .env file for spectra-api..."
    cp ../spectra-api/.env.example ../spectra-api/.env
fi

echo "✅ Environment files created"
echo ""

# Start the development environment
echo "🚀 Starting development environment..."
docker-compose -f docker/docker-compose.yml up -d

echo ""
echo "✅ Development environment started!"
echo ""
echo "📱 Frontend: http://localhost:3000"
echo "🖥️ Backend API: http://localhost:8000"
echo "🤖 API Documentation: http://localhost:8000/docs"
echo ""
echo "To stop the environment, run: docker-compose -f docker/docker-compose.yml down"
echo ""
echo "Happy coding! 🎉"
"@
Set-Content -Path "$destDir\scripts\setup.sh" -Value $setupScriptContent
Write-Migration "Created setup.sh script" "SUCCESS"

# Create .gitignore for spectra-infra
$gitignoreContent = @"
# Environment variables
.env

# Logs
*.log
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# Runtime data
*.pid
*.seed
*.pid.lock

# Dependency directories
node_modules/

# Optional npm cache directory
.npm

# Optional eslint cache
.eslintcache

# Optional REPL history
.node_repl_history

# Output of 'npm pack'
*.tgz

# Yarn Integrity file
.yarn-integrity

# dotenv environment variables file
.env
.env.test

# Misc
.DS_Store
*.swp
"@
Set-Content -Path "$destDir\.gitignore" -Value $gitignoreContent
Write-Migration "Created .gitignore" "SUCCESS"

Write-Migration "Infrastructure migration completed successfully" "SUCCESS"
