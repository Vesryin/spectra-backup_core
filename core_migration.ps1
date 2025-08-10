# Core Migration Script for Spectra AI
# Migrating shared code to spectra-core repository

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
$destDir = "c:\Users\PAC\Documents\spectra-core"

# Ensure destination directory exists
if (-not (Test-Path $destDir)) {
    New-Item -Path $destDir -ItemType Directory -Force | Out-Null
    Write-Migration "Created destination directory: $destDir" "SUCCESS"
}

# Ensure packages directories exist
$aiCorePath = "$destDir\packages\ai-core"
$tsUtilsPath = "$destDir\packages\ts-utils"

if (-not (Test-Path $aiCorePath)) {
    New-Item -Path $aiCorePath -ItemType Directory -Force | Out-Null
    Write-Migration "Created ai-core package directory" "SUCCESS"
}

if (-not (Test-Path $tsUtilsPath)) {
    New-Item -Path $tsUtilsPath -ItemType Directory -Force | Out-Null
    Write-Migration "Created ts-utils package directory" "SUCCESS"
}

# Create subdirectories
$aiCoreSubdirs = @(
    "src",
    "tests",
    "examples"
)

foreach ($dir in $aiCoreSubdirs) {
    if (-not (Test-Path "$aiCorePath\$dir")) {
        New-Item -Path "$aiCorePath\$dir" -ItemType Directory -Force | Out-Null
        Write-Migration "Created ai-core/$dir directory" "SUCCESS"
    }
}

$tsUtilsSubdirs = @(
    "src",
    "tests"
)

foreach ($dir in $tsUtilsSubdirs) {
    if (-not (Test-Path "$tsUtilsPath\$dir")) {
        New-Item -Path "$tsUtilsPath\$dir" -ItemType Directory -Force | Out-Null
        Write-Migration "Created ts-utils/$dir directory" "SUCCESS"
    }
}

# Extract AI provider code from main.py
Write-Migration "Extracting AI provider code from main.py..." "INFO"

# Create ai-core files
$providersPy = @"
"""
Spectra AI Provider Interfaces

This module defines the core interfaces and implementations for AI providers used in Spectra.
"""
import os
from abc import ABC, abstractmethod
from typing import Any, Dict, List, Optional

import structlog

logger = structlog.get_logger()

class AIProvider(ABC):
    """Abstract base class for AI providers"""
    
    def __init__(self, name: str):
        self.name = name
        self.available = False
        self.models: List[str] = []
    
    @abstractmethod
    async def chat(self, messages: List[Dict[str, str]], model: str, **kwargs) -> Dict[str, Any]:
        """Generate chat response"""
        pass
    
    def get_models(self) -> List[str]:
        """Get available models"""
        return self.models
    
    def is_available(self) -> bool:
        """Check if provider is available"""
        return self.available
    
    def refresh_availability(self) -> None:
        """Refresh provider availability - override in subclasses"""
        pass

class AIManager:
    """Manager class for multiple AI providers"""
    
    def __init__(self):
        """Initialize with no providers"""
        self.providers: Dict[str, AIProvider] = {}
        self.preferred_provider: Optional[str] = None
        self.preferred_model: Optional[str] = None
        self.auto_model_enabled = True
        self.failed_models: set[str] = set()
        
    def register_provider(self, name: str, provider: AIProvider) -> None:
        """Register a new AI provider"""
        self.providers[name] = provider
        logger.info(f"provider_registered", name=name, available=provider.is_available())
        
        # Set as preferred if it's the first available provider
        if provider.is_available() and not self.preferred_provider:
            self.preferred_provider = name
            if provider.models:
                self.preferred_model = provider.models[0]
                
    def get_available_providers(self) -> List[str]:
        """Get list of available provider names"""
        return [name for name, provider in self.providers.items() if provider.is_available()]
    
    def get_all_available_models(self) -> List[str]:
        """Get all available models from all providers"""
        all_models = []
        for provider_name, provider in self.providers.items():
            if provider.is_available():
                provider_models = [f"{provider_name}:{model}" for model in provider.get_models()]
                all_models.extend(provider_models)
        return all_models
    
    def refresh_all_providers(self) -> None:
        """Refresh all providers"""
        for provider in self.providers.values():
            provider.refresh_availability()
            
    def get_best_provider_model(self, message: str) -> tuple[str, str]:
        """Get the best provider and model for a given message"""
        if not self.providers:
            return "", ""
            
        if not self.auto_model_enabled and self.preferred_provider and self.preferred_model:
            return self.preferred_provider, self.preferred_model
            
        # Implement context-based provider/model selection logic here
        # For now, return the preferred provider/model
        if self.preferred_provider and self.preferred_model:
            return self.preferred_provider, self.preferred_model
            
        # Fallback to first available provider and model
        for name, provider in self.providers.items():
            if provider.is_available() and provider.models:
                return name, provider.models[0]
                
        return "", ""
"@
Set-Content -Path "$aiCorePath\src\providers.py" -Value $providersPy
Write-Migration "Created ai-core/src/providers.py" "SUCCESS"

$ollamaPy = @"
"""
Ollama provider implementation for Spectra AI
"""
import asyncio
import os
from typing import Any, Dict, List

from .providers import AIProvider, logger

try:
    import ollama
    OLLAMA_AVAILABLE = True
except ImportError:
    OLLAMA_AVAILABLE = False
    logger.warning("ollama_import_failed")

class OllamaProvider(AIProvider):
    """Ollama local models provider"""
    
    def __init__(self):
        super().__init__("ollama")
        self.host = os.getenv('OLLAMA_HOST', 'http://localhost:11434')
        self.timeout = int(os.getenv('OLLAMA_TIMEOUT', '30'))
        self._check_availability()
    
    def _check_availability(self):
        """Check if Ollama is available"""
        if not OLLAMA_AVAILABLE:
            self.available = False
            self.models = []
            return
            
        try:
            client = ollama.Client(host=self.host, timeout=self.timeout)
            response = client.list()
            # Extract model names correctly from Ollama response
            self.models = []
            for model_info in response.get('models', []):
                if hasattr(model_info, 'model'):
                    # New ollama client returns objects
                    model_name = model_info.model
                elif isinstance(model_info, dict):
                    # Fallback for dict format
                    model_name = model_info.get('model') or model_info.get('name')
                else:
                    continue
                
                if model_name:
                    self.models.append(model_name)
            
            self.available = len(self.models) > 0
            if self.available:
                logger.info(f"ollama_models_found", count=len(self.models), models=self.models)
        except Exception as e:
            logger.warning(f"ollama_connection_failed", error=str(e))
            self.available = False
            self.models = []
    
    def refresh_availability(self) -> None:
        """Refresh Ollama availability"""
        self._check_availability()
    
    async def chat(self, messages: List[Dict[str, str]], model: str, **kwargs) -> Dict[str, Any]:
        """Generate chat response using Ollama"""
        if not OLLAMA_AVAILABLE:
            raise RuntimeError("Ollama is not available. Please install the ollama package.")
            
        try:
            client = ollama.Client(host=self.host, timeout=self.timeout)
            response = await asyncio.to_thread(
                client.chat,
                model=model,
                messages=messages,
                options=kwargs.get('options', {})
            )
            return {
                "content": response['message']['content'],
                "model": model,
                "provider": "ollama"
            }
        except Exception as e:
            logger.error("ollama_chat_error", error=str(e))
            raise RuntimeError(f"Ollama error: {str(e)}")
"@
Set-Content -Path "$aiCorePath\src\ollama_provider.py" -Value $ollamaPy
Write-Migration "Created ai-core/src/ollama_provider.py" "SUCCESS"

$openaiPy = @"
"""
OpenAI provider implementation for Spectra AI
"""
import asyncio
import os
from typing import Any, Dict, List

from .providers import AIProvider, logger

try:
    import openai
    OPENAI_AVAILABLE = True
except ImportError:
    OPENAI_AVAILABLE = False
    logger.warning("openai_import_failed")

class OpenAIProvider(AIProvider):
    """OpenAI ChatGPT provider"""
    
    def __init__(self):
        super().__init__("openai")
        self.api_key = os.getenv('OPENAI_API_KEY')
        self.default_model = os.getenv('OPENAI_MODEL', 'gpt-4o-mini')
        self.models = ['gpt-4o', 'gpt-4o-mini', 'gpt-4', 'gpt-3.5-turbo']
        self.available = OPENAI_AVAILABLE and bool(self.api_key)
        if self.available:
            self.client = openai.OpenAI(api_key=self.api_key)
    
    async def chat(self, messages: List[Dict[str, str]], model: str, **kwargs) -> Dict[str, Any]:
        """Generate chat response using OpenAI"""
        if not self.available:
            raise RuntimeError("OpenAI is not available. Please check your API key.")
        
        try:
            response = await asyncio.to_thread(
                self.client.chat.completions.create,
                model=model or self.default_model,
                messages=messages,
                temperature=kwargs.get('temperature', 0.7),
                max_tokens=kwargs.get('max_tokens', 2048)
            )
            return {
                "content": response.choices[0].message.content,
                "model": model or self.default_model,
                "provider": "openai"
            }
        except Exception as e:
            logger.error("openai_chat_error", error=str(e))
            raise RuntimeError(f"OpenAI error: {str(e)}")
"@
Set-Content -Path "$aiCorePath\src\openai_provider.py" -Value $openaiPy
Write-Migration "Created ai-core/src/openai_provider.py" "SUCCESS"

$anthropicPy = @"
"""
Anthropic provider implementation for Spectra AI
"""
import asyncio
import os
from typing import Any, Dict, List

from .providers import AIProvider, logger

try:
    import anthropic
    ANTHROPIC_AVAILABLE = True
except ImportError:
    ANTHROPIC_AVAILABLE = False
    logger.warning("anthropic_import_failed")

class AnthropicProvider(AIProvider):
    """Anthropic Claude provider"""
    
    def __init__(self):
        super().__init__("anthropic")
        self.api_key = os.getenv('ANTHROPIC_API_KEY')
        self.default_model = os.getenv('CLAUDE_MODEL', 'claude-3-haiku-20240307')
        self.models = ['claude-3-5-sonnet-20241022', 'claude-3-haiku-20240307', 'claude-3-sonnet-20240229']
        self.available = ANTHROPIC_AVAILABLE and bool(self.api_key)
        if self.available:
            self.client = anthropic.Anthropic(api_key=self.api_key)
    
    async def chat(self, messages: List[Dict[str, str]], model: str, **kwargs) -> Dict[str, Any]:
        """Generate chat response using Anthropic Claude"""
        if not self.available:
            raise RuntimeError("Anthropic is not available. Please check your API key.")
        
        try:
            # Convert messages format for Claude
            system_message = ""
            claude_messages = []
            
            for msg in messages:
                if msg["role"] == "system":
                    system_message = msg["content"]
                else:
                    claude_messages.append(msg)
            
            response = await asyncio.to_thread(
                self.client.messages.create,
                model=model or self.default_model,
                max_tokens=kwargs.get('max_tokens', 2048),
                temperature=kwargs.get('temperature', 0.7),
                system=system_message,
                messages=claude_messages
            )
            return {
                "content": response.content[0].text,
                "model": model or self.default_model,
                "provider": "anthropic"
            }
        except Exception as e:
            logger.error("claude_chat_error", error=str(e))
            raise RuntimeError(f"Claude error: {str(e)}")
"@
Set-Content -Path "$aiCorePath\src\anthropic_provider.py" -Value $anthropicPy
Write-Migration "Created ai-core/src/anthropic_provider.py" "SUCCESS"

$initPy = @"
"""
Spectra AI Core Package
"""

__version__ = "1.0.0"

from .providers import AIProvider, AIManager
from .ollama_provider import OllamaProvider
from .openai_provider import OpenAIProvider
from .anthropic_provider import AnthropicProvider

__all__ = [
    'AIProvider',
    'AIManager',
    'OllamaProvider',
    'OpenAIProvider',
    'AnthropicProvider',
]
"@
Set-Content -Path "$aiCorePath\src\__init__.py" -Value $initPy
Write-Migration "Created ai-core/src/__init__.py" "SUCCESS"

# Create pyproject.toml for ai-core
$pyprojectToml = @"
[build-system]
requires = ["setuptools>=61.0"]
build-backend = "setuptools.build_meta"

[project]
name = "spectra-ai-core"
version = "1.0.0"
description = "Core AI provider interfaces and implementations for Spectra AI"
readme = "README.md"
requires-python = ">=3.8"
license = { text = "Private" }
authors = [
    { name = "Vesryin" }
]
dependencies = [
    "structlog>=23.3.0",
]

[project.optional-dependencies]
ollama = ["ollama>=0.1.20"]
openai = ["openai>=1.0.0"]
anthropic = ["anthropic>=0.18.0"]
dev = [
    "black>=23.12.1",
    "isort>=5.13.2",
    "mypy>=1.8.0",
    "pytest>=7.4.3",
    "pytest-cov>=4.1.0",
    "pytest-asyncio>=0.23.5",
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
Set-Content -Path "$aiCorePath\pyproject.toml" -Value $pyprojectToml
Write-Migration "Created ai-core/pyproject.toml" "SUCCESS"

# Create README.md for ai-core
$readmeContent = @"
# Spectra AI Core

Core AI provider interfaces and implementations for Spectra AI.

## Features

- Abstract AI provider interface
- Implementations for OpenAI, Anthropic, and Ollama
- AI manager for provider management and selection
- Async chat interface

## Installation

### Basic Installation

```bash
pip install -e .
```

### With Provider Dependencies

```bash
# With all providers
pip install -e ".[ollama,openai,anthropic]"

# With specific providers
pip install -e ".[openai,anthropic]"
```

## Usage

```python
import os
from spectra_ai_core import AIManager, OllamaProvider, OpenAIProvider, AnthropicProvider

# Set up environment variables
os.environ['OPENAI_API_KEY'] = 'your-api-key'

# Create AI manager
manager = AIManager()

# Register providers
manager.register_provider('ollama', OllamaProvider())
manager.register_provider('openai', OpenAIProvider())
manager.register_provider('anthropic', AnthropicProvider())

# Get available providers
available_providers = manager.get_available_providers()
print(f"Available providers: {available_providers}")

# Get all available models
available_models = manager.get_all_available_models()
print(f"Available models: {available_models}")

# Select best provider/model for a message
provider_name, model_name = manager.get_best_provider_model("Write some code to solve this problem")

# Chat with the selected provider/model
if provider_name and model_name:
    provider = manager.providers[provider_name]
    messages = [
        {"role": "system", "content": "You are a helpful assistant."},
        {"role": "user", "content": "Tell me a joke about AI"}
    ]
    response = await provider.chat(messages, model_name)
    print(f"Response: {response['content']}")
```

## Development

### Setup

```bash
# Create a virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install development dependencies
pip install -e ".[ollama,openai,anthropic,dev]"
```

### Testing

```bash
pytest
```

## License

All rights reserved. This is a private project.
"@
Set-Content -Path "$aiCorePath\README.md" -Value $readmeContent
Write-Migration "Created ai-core/README.md" "SUCCESS"

# Create TS Utils package

# Create tsconfig.json for ts-utils
$tsconfigJson = @"
{
  "compilerOptions": {
    "target": "es2018",
    "module": "commonjs",
    "declaration": true,
    "outDir": "./dist",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules", "**/*.test.ts"]
}
"@
Set-Content -Path "$tsUtilsPath\tsconfig.json" -Value $tsconfigJson
Write-Migration "Created ts-utils/tsconfig.json" "SUCCESS"

# Create package.json for ts-utils
$packageJson = @"
{
  "name": "@spectra/ts-utils",
  "version": "1.0.0",
  "description": "TypeScript utilities for Spectra AI",
  "main": "dist/index.js",
  "types": "dist/index.d.ts",
  "scripts": {
    "build": "tsc",
    "test": "jest",
    "clean": "rimraf dist",
    "prepare": "npm run clean && npm run build"
  },
  "keywords": [
    "spectra",
    "ai",
    "utils",
    "typescript"
  ],
  "author": "Vesryin",
  "license": "UNLICENSED",
  "private": true,
  "devDependencies": {
    "@types/jest": "^29.5.7",
    "@types/node": "^20.8.10",
    "jest": "^29.7.0",
    "rimraf": "^5.0.5",
    "ts-jest": "^29.1.1",
    "typescript": "^5.2.2"
  },
  "dependencies": {
    "axios": "^1.7.7"
  },
  "files": [
    "dist/**/*"
  ]
}
"@
Set-Content -Path "$tsUtilsPath\package.json" -Value $packageJson
Write-Migration "Created ts-utils/package.json" "SUCCESS"

# Create source files for ts-utils
$typesTs = @"
/**
 * Common types for Spectra AI chat functionality
 */

/**
 * Chat message format
 */
export interface ChatMessage {
  /**
   * Role of the message sender
   */
  role: 'user' | 'assistant' | 'system';
  
  /**
   * Content of the message
   */
  content: string;
  
  /**
   * Optional timestamp
   */
  timestamp?: string;
}

/**
 * Chat response from the API
 */
export interface ChatResponse {
  /**
   * Response text from the AI
   */
  response: string;
  
  /**
   * Model used to generate the response
   */
  model: string;
  
  /**
   * Duplicate of model for backward compatibility
   */
  model_used?: string;
  
  /**
   * Processing time in seconds
   */
  processing_time: number;
  
  /**
   * Response timestamp (ISO format)
   */
  timestamp?: string;
}

/**
 * Chat request format
 */
export interface ChatRequest {
  /**
   * Message text
   */
  message: string;
  
  /**
   * Optional conversation history
   */
  history?: ChatMessage[];
}

/**
 * Status response from the API
 */
export interface StatusResponse {
  /**
   * Service status
   */
  status: string;
  
  /**
   * Active AI provider
   */
  ai_provider: string;
  
  /**
   * Ollama connection status
   */
  ollama_status: string;
  
  /**
   * Current active model
   */
  model: string;
  
  /**
   * List of available models
   */
  available_models: string[];
  
  /**
   * Response timestamp (ISO format)
   */
  timestamp: string;
}

/**
 * Model list response
 */
export interface ModelListResponse {
  /**
   * Current active model
   */
  current: string;
  
  /**
   * List of available models
   */
  available: string[];
  
  /**
   * Preferred model
   */
  preferred: string;
  
  /**
   * Response timestamp (ISO format)
   */
  timestamp: string;
}
"@
if (-not (Test-Path "$tsUtilsPath\src")) {
    New-Item -Path "$tsUtilsPath\src" -ItemType Directory -Force | Out-Null
}
Set-Content -Path "$tsUtilsPath\src\types.ts" -Value $typesTs
Write-Migration "Created ts-utils/src/types.ts" "SUCCESS"

$clientTs = @"
/**
 * Spectra AI API client
 */
import axios, { AxiosInstance } from 'axios';
import { ChatMessage, ChatRequest, ChatResponse, ModelListResponse, StatusResponse } from './types';

/**
 * Configuration for the Spectra API client
 */
export interface SpectraClientConfig {
  /**
   * API base URL
   */
  baseUrl: string;
  
  /**
   * Request timeout in milliseconds
   */
  timeout?: number;
  
  /**
   * Headers to include in all requests
   */
  headers?: Record<string, string>;
}

/**
 * Spectra API client
 */
export class SpectraClient {
  private client: AxiosInstance;
  
  /**
   * Create a new Spectra API client
   * @param config Client configuration
   */
  constructor(config: SpectraClientConfig) {
    this.client = axios.create({
      baseURL: config.baseUrl,
      timeout: config.timeout || 30000,
      headers: {
        'Content-Type': 'application/json',
        ...config.headers,
      },
    });
  }
  
  /**
   * Send a chat message to the API
   * @param message Message text
   * @param history Optional conversation history
   * @returns Chat response
   */
  async chat(message: string, history: ChatMessage[] = []): Promise<ChatResponse> {
    const request: ChatRequest = { message, history };
    const response = await this.client.post<ChatResponse>('/api/chat', request);
    return response.data;
  }
  
  /**
   * Get server status
   * @returns Status response
   */
  async getStatus(): Promise<StatusResponse> {
    const response = await this.client.get<StatusResponse>('/api/status');
    return response.data;
  }
  
  /**
   * Get available models
   * @returns Model list response
   */
  async getModels(): Promise<ModelListResponse> {
    const response = await this.client.get<ModelListResponse>('/api/models');
    return response.data;
  }
  
  /**
   * Select active model
   * @param model Model name
   * @returns Model selection response
   */
  async selectModel(model: string): Promise<any> {
    const response = await this.client.post('/api/models/select', { model });
    return response.data;
  }
  
  /**
   * Refresh models list
   * @returns Updated model list
   */
  async refreshModels(): Promise<ModelListResponse> {
    const response = await this.client.post<ModelListResponse>('/api/models/refresh');
    return response.data;
  }
  
  /**
   * Toggle auto model selection
   * @param enabled Whether auto model selection should be enabled
   * @returns Toggle response
   */
  async toggleAutoModel(enabled?: boolean): Promise<any> {
    const response = await this.client.post('/api/auto-model', { enabled });
    return response.data;
  }
  
  /**
   * Get system metrics
   * @returns Metrics response
   */
  async getMetrics(): Promise<any> {
    const response = await this.client.get('/api/metrics');
    return response.data;
  }
}

/**
 * Create a Spectra client with the given base URL
 * @param baseUrl API base URL
 * @returns Configured Spectra client
 */
export function createSpectraClient(baseUrl: string): SpectraClient {
  return new SpectraClient({ baseUrl });
}
"@
Set-Content -Path "$tsUtilsPath\src\client.ts" -Value $clientTs
Write-Migration "Created ts-utils/src/client.ts" "SUCCESS"

$indexTs = @"
/**
 * Spectra TS Utils
 */

export * from './types';
export * from './client';
"@
Set-Content -Path "$tsUtilsPath\src\index.ts" -Value $indexTs
Write-Migration "Created ts-utils/src/index.ts" "SUCCESS"

# Create README.md for ts-utils
$readmeContent = @"
# Spectra TS Utils

TypeScript utilities for Spectra AI.

## Features

- TypeScript type definitions for Spectra API
- API client with full endpoint coverage
- Helper functions for chat interactions

## Installation

### Local Development

```bash
# Clone the repository
git clone https://github.com/Vesryin/spectra-core.git
cd spectra-core/packages/ts-utils

# Install dependencies
npm install

# Build the package
npm run build
```

### Using in Another Project

```bash
# Using npm link
cd spectra-core/packages/ts-utils
npm link
cd path/to/your/project
npm link @spectra/ts-utils

# Or add as a git dependency in package.json
"dependencies": {
  "@spectra/ts-utils": "github:Vesryin/spectra-core#main/packages/ts-utils"
}
```

## Usage

```typescript
import { createSpectraClient, ChatMessage } from '@spectra/ts-utils';

// Create client
const client = createSpectraClient('http://localhost:8000');

// Chat with Spectra
async function chatWithSpectra() {
  const history: ChatMessage[] = [
    { role: 'system', content: 'You are Spectra, an emotionally intelligent AI assistant.' },
    { role: 'user', content: 'Hello!' },
    { role: 'assistant', content: 'Hi there! How can I help you today?' }
  ];
  
  try {
    const response = await client.chat('Tell me about yourself', history);
    console.log(response.response);
  } catch (error) {
    console.error('Error:', error);
  }
}

// Get available models
async function getModels() {
  try {
    const models = await client.getModels();
    console.log('Current model:', models.current);
    console.log('Available models:', models.available);
  } catch (error) {
    console.error('Error:', error);
  }
}
```

## Development

```bash
# Run tests
npm test

# Build
npm run build

# Clean
npm run clean
```

## License

All rights reserved. This is a private project.
"@
Set-Content -Path "$tsUtilsPath\README.md" -Value $readmeContent
Write-Migration "Created ts-utils/README.md" "SUCCESS"

# Create README.md for spectra-core repository
$repoReadmeContent = @"
# Spectra Core

Shared libraries and packages for the Spectra AI ecosystem.

## Packages

### AI Core

Python package providing AI provider interfaces and implementations:

- Abstract AI provider interface
- Implementations for OpenAI, Anthropic, and Ollama
- AI manager for provider management and selection

[Go to AI Core](./packages/ai-core)

### TS Utils

TypeScript utilities for Spectra AI:

- TypeScript type definitions
- API client
- Helper functions

[Go to TS Utils](./packages/ts-utils)

## Getting Started

### AI Core

```bash
cd packages/ai-core
pip install -e ".[ollama,openai,anthropic,dev]"
```

### TS Utils

```bash
cd packages/ts-utils
npm install
npm run build
```

## Local Development

### Using in Other Projects

#### AI Core

```bash
# From your project
pip install -e path/to/spectra-core/packages/ai-core
```

#### TS Utils

```bash
# From ts-utils directory
npm link

# From your project
npm link @spectra/ts-utils
```

## License

All rights reserved. This is a private project.
"@
Set-Content -Path "$destDir\README.md" -Value $repoReadmeContent
Write-Migration "Created repository README.md" "SUCCESS"

# Create .gitignore for spectra-core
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

# Node
node_modules/
dist/
coverage/
npm-debug.log*
yarn-debug.log*
yarn-error.log*
.pnp.*
.npm
.node_repl_history
.yarn-integrity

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

# Misc
.DS_Store
"@
Set-Content -Path "$destDir\.gitignore" -Value $gitignoreContent
Write-Migration "Created .gitignore" "SUCCESS"

Write-Migration "Core package migration completed successfully" "SUCCESS"
