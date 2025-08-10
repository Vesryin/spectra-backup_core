# API Migration Script for Spectra AI
# Migrating backend to spectra-api repository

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
$destDir = "c:\Users\PAC\Documents\spectra-api"

# Ensure destination directory exists
if (-not (Test-Path $destDir)) {
    New-Item -Path $destDir -ItemType Directory -Force | Out-Null
    Write-Migration "Created destination directory: $destDir" "SUCCESS"
}

# Copy files from backend to spectra-api
Write-Migration "Starting migration of backend files to spectra-api..." "INFO"

try {
    # Copy main Python file to app directory
    if (Test-Path "$sourceDir\main.py") {
        Copy-Item -Path "$sourceDir\main.py" -Destination "$destDir\app\main.py" -Force
        Write-Migration "Copied main.py to app/main.py" "SUCCESS"
    }
    else {
        Write-Migration "File not found: $sourceDir\main.py" "WARNING"
    }
    
    # Copy API directory contents
    if (Test-Path "$sourceDir\api") {
        Copy-Item -Path "$sourceDir\api\*" -Destination "$destDir\api" -Recurse -Force
        Write-Migration "Copied api directory" "SUCCESS"
    }
    else {
        Write-Migration "Directory not found: $sourceDir\api" "WARNING"
    }
    
    # Copy tests directory
    if (Test-Path "$sourceDir\tests") {
        Copy-Item -Path "$sourceDir\tests\*" -Destination "$destDir\tests" -Recurse -Force
        Write-Migration "Copied tests directory" "SUCCESS"
    }
    else {
        Write-Migration "Directory not found: $sourceDir\tests" "WARNING"
    }
    
    # Copy specific files
    $files = @(
        "requirements.txt",
        "requirements.in",
        "pytest.ini",
        "conftest.py",
        "railway.toml",
        "runtime.txt",
        "Procfile"
    )
    
    foreach ($file in $files) {
        if (Test-Path "$sourceDir\$file") {
            Copy-Item -Path "$sourceDir\$file" -Destination "$destDir" -Force
            Write-Migration "Copied $file" "SUCCESS"
        }
        else {
            Write-Migration "File not found: $sourceDir\$file" "WARNING"
        }
    }
    
    # Copy personality prompt
    if (Test-Path "$sourceDir\spectra_prompt.md") {
        Copy-Item -Path "$sourceDir\spectra_prompt.md" -Destination "$destDir\app\prompts\spectra_prompt.md" -Force
        Write-Migration "Copied spectra_prompt.md to app/prompts/spectra_prompt.md" "SUCCESS"
    }
    else {
        Write-Migration "File not found: $sourceDir\spectra_prompt.md" "WARNING"
    }
    
    Write-Migration "Migration of backend files completed successfully" "SUCCESS"
}
catch {
    Write-Migration "Error during migration: $_" "ERROR"
}

# Create pyproject.toml
$pyprojectToml = @"
[build-system]
requires = ["setuptools>=61.0"]
build-backend = "setuptools.build_meta"

[project]
name = "spectra-api"
version = "1.0.0"
description = "Backend API for Spectra AI, an emotionally intelligent assistant"
readme = "README.md"
requires-python = ">=3.8"
license = { text = "Private" }
authors = [
    { name = "Vesryin" }
]
dependencies = [
    "fastapi>=0.110.0",
    "uvicorn>=0.27.1",
    "pydantic>=2.6.1",
    "structlog>=23.3.0",
    "python-dotenv>=1.0.0",
    "pytest>=7.4.3",
    "httpx>=0.26.0",
]

[project.optional-dependencies]
dev = [
    "black>=23.12.1",
    "isort>=5.13.2",
    "mypy>=1.8.0",
    "pytest>=7.4.3",
    "pytest-cov>=4.1.0",
]

[tool.black]
line-length = 88
target-version = ["py38", "py39", "py310", "py311"]

[tool.isort]
profile = "black"
line_length = 88

[tool.mypy]
python_version = "3.8"
warn_return_any = true
warn_unused_configs = true
disallow_untyped_defs = true
disallow_incomplete_defs = true
"@
Set-Content -Path "$destDir\pyproject.toml" -Value $pyprojectToml
Write-Migration "Created pyproject.toml" "SUCCESS"

# Create __init__.py files for proper Python package structure
$initPyFiles = @(
    "app\__init__.py",
    "app\prompts\__init__.py",
    "tests\__init__.py"
)

foreach ($file in $initPyFiles) {
    $content = @"
"""
Spectra API - $file
"""
"@
    Set-Content -Path "$destDir\$file" -Value $content
    Write-Migration "Created $file" "SUCCESS"
}

# Create main __init__.py with version
$mainInitPy = @"
"""
Spectra API
"""

__version__ = "1.0.0"
"@
Set-Content -Path "$destDir\app\__init__.py" -Value $mainInitPy
Write-Migration "Created app/__init__.py with version" "SUCCESS"

# Create .env.example
$envExampleContent = @"
# Spectra API Environment Variables

# Server settings
HOST=0.0.0.0
PORT=8000
ENVIRONMENT=development
SPECTRA_LOG_FORMAT=console  # console or json
SPECTRA_LOG_LEVEL=info

# CORS settings
ALLOWED_ORIGINS=http://localhost:3000,https://spectra-web.vercel.app

# AI Providers
AI_PROVIDERS=ollama,openai,anthropic  # Comma-separated provider priority order

# OpenAI settings
OPENAI_API_KEY=
OPENAI_MODEL=gpt-4o-mini

# Anthropic settings
ANTHROPIC_API_KEY=
CLAUDE_MODEL=claude-3-haiku-20240307

# Ollama settings
OLLAMA_HOST=http://localhost:11434
OLLAMA_MODEL=openhermes:7b-mistral-v2.5-q4_K_M
OLLAMA_TIMEOUT=30

# Cache settings
MODEL_CACHE_TTL=300
PERSONALITY_CHECK_INTERVAL=5

# Feature flags
SPECTRA_AUTO_MODEL=true
"@
Set-Content -Path "$destDir\.env.example" -Value $envExampleContent
Write-Migration "Created .env.example file" "SUCCESS"

# Create Dockerfile
$dockerfileContent = @"
FROM python:3.11-slim as builder

WORKDIR /app

# Install build dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements files
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

FROM python:3.11-slim

WORKDIR /app

# Copy installed packages from builder
COPY --from=builder /usr/local/lib/python3.11/site-packages /usr/local/lib/python3.11/site-packages

# Copy application code
COPY . /app/

# Environment variables
ENV HOST=0.0.0.0
ENV PORT=8000
ENV ENVIRONMENT=production
ENV PYTHONPATH=/app

# Create a non-root user
RUN useradd -m spectra && \
    chown -R spectra:spectra /app

# Switch to non-root user
USER spectra

# Start the application
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
"@
Set-Content -Path "$destDir\Dockerfile" -Value $dockerfileContent
Write-Migration "Created Dockerfile" "SUCCESS"

# Create start.sh script
$startShContent = @"
#!/bin/bash
# Start script for Spectra API

# Load environment variables from .env file if it exists
if [ -f .env ]; then
    echo "Loading environment variables from .env file"
    set -a
    source .env
    set +a
fi

# Set default values for environment variables
export HOST=\${HOST:-"0.0.0.0"}
export PORT=\${PORT:-8000}
export ENVIRONMENT=\${ENVIRONMENT:-"development"}

echo "Starting Spectra API on \$HOST:\$PORT"
echo "Environment: \$ENVIRONMENT"

# Start the application
if [ "\$ENVIRONMENT" == "development" ]; then
    echo "Running in development mode with auto-reload"
    uvicorn app.main:app --host \$HOST --port \$PORT --reload
else
    echo "Running in production mode"
    uvicorn app.main:app --host \$HOST --port \$PORT
fi
"@
Set-Content -Path "$destDir\start.sh" -Value $startShContent -NoNewline
Write-Migration "Created start.sh script" "SUCCESS"

# Create .gitignore
$gitignoreContent = @"
# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
build/
develop-eggs/
dist/
downloads/
eggs/
.eggs/
lib/
lib64/
parts/
sdist/
var/
wheels/
*.egg-info/
.installed.cfg
*.egg

# Environment
.env
.venv
env/
venv/
ENV/

# IDE
.idea/
.vscode/
*.swp
*.swo

# Testing
.coverage
htmlcov/
.pytest_cache/
.mypy_cache/

# Logs
logs/
*.log

# Misc
.DS_Store
"@
Set-Content -Path "$destDir\.gitignore" -Value $gitignoreContent
Write-Migration "Created .gitignore" "SUCCESS"

# Create README.md
$readmeContent = @"
# Spectra API

Backend for Spectra AI, an emotionally intelligent AI assistant.

## Features

- FastAPI backend with async support
- Multiple AI provider integration (OpenAI, Claude, Ollama)
- Dynamic model selection
- Personality hot-reloading
- Structured logging

## Getting Started

### Prerequisites

- Python 3.8+
- Ollama (for local AI models) - [Download](https://ollama.ai/download)
- API keys for OpenAI and/or Anthropic (optional)

### Installation

1. Clone the repository:

\`\`\`bash
git clone https://github.com/Vesryin/spectra-api.git
cd spectra-api
\`\`\`

2. Create a virtual environment:

\`\`\`bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
\`\`\`

3. Install dependencies:

\`\`\`bash
pip install -r requirements.txt
\`\`\`

4. Create a \`.env\` file based on \`.env.example\`:

\`\`\`bash
cp .env.example .env
\`\`\`

Update the environment variables as needed.

### Running Locally

1. Start Ollama (if using local models):

\`\`\`bash
ollama serve
\`\`\`

2. In a separate terminal, start the API server:

\`\`\`bash
chmod +x start.sh
./start.sh
\`\`\`

Or on Windows:

\`\`\`bash
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
\`\`\`

The API will be available at http://localhost:8000.

## API Documentation

When the server is running, documentation is available at:

- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

## Key Endpoints

- `/api/chat` - Chat with Spectra AI
- `/api/status` - Get system status
- `/api/models` - List available models
- `/api/models/select` - Select active model
- `/api/metrics` - Get system metrics

## Testing

\`\`\`bash
pytest
\`\`\`

## Deployment

### Railway

This project is set up for deployment on Railway:

1. Connect your GitHub repository to Railway
2. Configure the environment variables in Railway's dashboard
3. Deploy

### Docker

Build and run the Docker container:

\`\`\`bash
docker build -t spectra-api .
docker run -p 8000:8000 --env-file .env spectra-api
\`\`\`

## Environment Variables

See \`.env.example\` for a full list of supported environment variables.

## License

All rights reserved. This is a private project.
"@
Set-Content -Path "$destDir\README.md" -Value $readmeContent
Write-Migration "Created README.md" "SUCCESS"

# Create railway.toml if it doesn't exist
if (-not (Test-Path "$destDir\railway.toml")) {
    $railwayToml = @"
[build]
builder = "DOCKERFILE"
dockerfilePath = "Dockerfile"

[deploy]
numReplicas = 1
healthcheckPath = "/health"
healthcheckTimeout = 5
restartPolicyType = "ON_FAILURE"
restartPolicyMaxRetries = 3

[metrics]
path = "/api/metrics"
"@
    Set-Content -Path "$destDir\railway.toml" -Value $railwayToml
    Write-Migration "Created railway.toml" "SUCCESS"
}

# Create app launcher file
$mainPy = @"
"""
Spectra API launcher script
"""

import os
from app.main import app

if __name__ == "__main__":
    import uvicorn
    
    host = os.getenv("HOST", "0.0.0.0")
    port = int(os.getenv("PORT", 8000))
    reload = os.getenv("ENVIRONMENT") == "development"
    
    print(f"🚀 Starting Spectra API on {host}:{port}")
    print(f"🔧 Environment: {os.getenv('ENVIRONMENT', 'production')}")
    
    uvicorn.run(
        "app.main:app",
        host=host,
        port=port,
        reload=reload,
        log_level="info"
    )
"@
Set-Content -Path "$destDir\main.py" -Value $mainPy
Write-Migration "Created main.py launcher" "SUCCESS"

Write-Migration "Backend migration completed successfully" "SUCCESS"
