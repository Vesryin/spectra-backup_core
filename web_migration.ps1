# Web Migration Script for Spectra AI
# Migrating frontend to spectra-web repository

# Log function
function Log-Migration {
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
$sourceDir = "c:\Users\PAC\Documents\Spectra-AI-Library-Version\frontend"
$destDir = "c:\Users\PAC\Documents\spectra-web"

# Ensure destination directory exists
if (-not (Test-Path $destDir)) {
    New-Item -Path $destDir -ItemType Directory -Force | Out-Null
    Log-Migration "Created destination directory: $destDir" "SUCCESS"
}

# Copy files from frontend to spectra-web
Log-Migration "Starting migration of frontend files to spectra-web..." "INFO"

try {
    # Copy specific directories
    $directories = @(
        "src"
    )
    
    foreach ($dir in $directories) {
        if (Test-Path "$sourceDir\$dir") {
            Copy-Item -Path "$sourceDir\$dir\*" -Destination "$destDir\src" -Recurse -Force
            Log-Migration "Copied $dir directory" "SUCCESS"
        }
        else {
            Log-Migration "Directory not found: $sourceDir\$dir" "WARNING"
        }
    }
    
    # Copy specific files
    $files = @(
        "package.json",
        "tsconfig.json",
        "tailwind.config.js",
        "postcss.config.js",
        "vercel.json",
        "README.md"
    )
    
    foreach ($file in $files) {
        if (Test-Path "$sourceDir\$file") {
            Copy-Item -Path "$sourceDir\$file" -Destination "$destDir" -Force
            Log-Migration "Copied $file" "SUCCESS"
        }
        else {
            Log-Migration "File not found: $sourceDir\$file" "WARNING"
        }
    }
    
    Log-Migration "Migration of frontend files completed successfully" "SUCCESS"
}
catch {
    Log-Migration "Error during migration: $_" "ERROR"
}

# Create .env.example
$envExampleContent = @"
# Spectra Web Environment Variables

# API URL - Required
NEXT_PUBLIC_API_URL=https://api.spectra.example.com

# Optional settings
NEXT_PUBLIC_APP_NAME=Spectra AI
"@

Set-Content -Path "$destDir\.env.example" -Value $envExampleContent
Log-Migration "Created .env.example file" "SUCCESS"

# Next.js conversion
Log-Migration "Setting up Next.js structure..." "INFO"

# Create necessary Next.js directories
$nextDirs = @(
    "src\app",
    "src\components",
    "src\styles",
    "public"
)

foreach ($dir in $nextDirs) {
    if (-not (Test-Path "$destDir\$dir")) {
        New-Item -Path "$destDir\$dir" -ItemType Directory -Force | Out-Null
        Log-Migration "Created Next.js directory: $dir" "SUCCESS"
    }
}

# Update package.json for Next.js
Log-Migration "Creating Next.js package.json..." "INFO"
$nextPackageJson = @"
{
  "name": "spectra-web",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "dev": "next dev",
    "build": "next build",
    "start": "next start",
    "lint": "next lint"
  },
  "dependencies": {
    "axios": "^1.7.7",
    "framer-motion": "^11.18.2",
    "lucide-react": "^0.539.0",
    "next": "^14.0.4",
    "react": "^18.2.0",
    "react-dom": "^18.2.0"
  },
  "devDependencies": {
    "@types/node": "^22.5.2",
    "@types/react": "^18.2.60",
    "@types/react-dom": "^18.2.19",
    "autoprefixer": "^10.4.20",
    "eslint": "^8.57.0",
    "eslint-config-next": "^14.0.4",
    "postcss": "^8.4.47",
    "tailwindcss": "^3.4.1",
    "typescript": "^5.9.2"
  }
}
"@
Set-Content -Path "$destDir\package.json" -Value $nextPackageJson
Log-Migration "Created Next.js package.json" "SUCCESS"

# Create Next.js tsconfig.json
$tsconfig = @"
{
  "compilerOptions": {
    "target": "es5",
    "lib": ["dom", "dom.iterable", "esnext"],
    "allowJs": true,
    "skipLibCheck": true,
    "strict": true,
    "forceConsistentCasingInFileNames": true,
    "noEmit": true,
    "esModuleInterop": true,
    "module": "esnext",
    "moduleResolution": "node",
    "resolveJsonModule": true,
    "isolatedModules": true,
    "jsx": "preserve",
    "incremental": true,
    "plugins": [
      {
        "name": "next"
      }
    ],
    "paths": {
      "@/*": ["./src/*"]
    }
  },
  "include": ["next-env.d.ts", "**/*.ts", "**/*.tsx", ".next/types/**/*.ts"],
  "exclude": ["node_modules"]
}
"@
Set-Content -Path "$destDir\tsconfig.json" -Value $tsconfig
Log-Migration "Created Next.js tsconfig.json" "SUCCESS"

# Create Next.js tailwind.config.js
$tailwindConfig = @"
/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    './src/pages/**/*.{js,ts,jsx,tsx,mdx}',
    './src/components/**/*.{js,ts,jsx,tsx,mdx}',
    './src/app/**/*.{js,ts,jsx,tsx,mdx}',
  ],
  theme: {
    extend: {
      colors: {
        primary: {
          50: '#f0f9ff',
          100: '#e0f2fe',
          200: '#bae6fd',
          300: '#7dd3fc',
          400: '#38bdf8',
          500: '#0ea5e9',
          600: '#0284c7',
          700: '#0369a1',
          800: '#075985',
          900: '#0c4a6e',
          950: '#082f49',
        },
      },
    },
  },
  plugins: [],
}
"@
Set-Content -Path "$destDir\tailwind.config.js" -Value $tailwindConfig
Log-Migration "Created Next.js tailwind.config.js" "SUCCESS"

# Create Next.js postcss.config.js
$postcssConfig = @"
module.exports = {
  plugins: {
    tailwindcss: {},
    autoprefixer: {},
  },
}
"@
Set-Content -Path "$destDir\postcss.config.js" -Value $postcssConfig
Log-Migration "Created Next.js postcss.config.js" "SUCCESS"

# Create Next.js app/page.tsx
$pageContent = @"
import Link from 'next/link'

export default function Home() {
  return (
    <div className="flex flex-col items-center justify-center min-h-screen py-2 text-center">
      <main className="flex flex-col items-center justify-center flex-1 px-4 sm:px-20 text-center">
        <h1 className="text-4xl font-bold mb-4">
          Welcome to <span className="text-primary-600">Spectra AI</span>
        </h1>
        <p className="text-xl mb-8">
          Your emotionally intelligent AI assistant
        </p>
        
        <Link 
          href="/chat" 
          className="px-6 py-3 rounded-md bg-primary-600 text-white font-medium hover:bg-primary-700 transition-colors"
        >
          Start Chatting
        </Link>
      </main>
    </div>
  )
}
"@
Set-Content -Path "$destDir\src\app\page.tsx" -Value $pageContent
Log-Migration "Created Next.js app/page.tsx" "SUCCESS"

# Create Next.js app/layout.tsx
$layoutContent = @"
import type { Metadata } from 'next'
import '@/styles/globals.css'

export const metadata: Metadata = {
  title: 'Spectra AI',
  description: 'Emotionally intelligent AI assistant',
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="en">
      <body className="bg-gray-50">
        {children}
      </body>
    </html>
  )
}
"@
Set-Content -Path "$destDir\src\app\layout.tsx" -Value $layoutContent
Log-Migration "Created Next.js app/layout.tsx" "SUCCESS"

# Create global CSS file
$globalCss = @"
@tailwind base;
@tailwind components;
@tailwind utilities;
"@
Set-Content -Path "$destDir\src\styles\globals.css" -Value $globalCss
Log-Migration "Created globals.css" "SUCCESS"

# Create Next.js app/chat/page.tsx
$chatPageContent = @"
'use client';

import { useState } from 'react';
import ChatComponent from '@/components/ChatComponent';
import { ChatMessage } from '@/types/chat';

export default function ChatPage() {
  const [messages, setMessages] = useState<ChatMessage[]>([]);

  return (
    <div className="flex flex-col min-h-screen">
      <header className="bg-primary-600 p-4 text-white">
        <h1 className="text-xl font-bold">Spectra AI Chat</h1>
      </header>
      
      <main className="flex-1 p-4 max-w-4xl mx-auto w-full">
        <ChatComponent messages={messages} setMessages={setMessages} />
      </main>
      
      <footer className="text-center p-4 text-sm text-gray-500">
        Powered by Spectra AI
      </footer>
    </div>
  );
}
"@

# Create chat route directory
if (-not (Test-Path "$destDir\src\app\chat")) {
    New-Item -Path "$destDir\src\app\chat" -ItemType Directory -Force | Out-Null
}
Set-Content -Path "$destDir\src\app\chat\page.tsx" -Value $chatPageContent
Log-Migration "Created Next.js app/chat/page.tsx" "SUCCESS"

# Create types directory
if (-not (Test-Path "$destDir\src\types")) {
    New-Item -Path "$destDir\src\types" -ItemType Directory -Force | Out-Null
}

# Create chat types
$chatTypesContent = @"
export interface ChatMessage {
  role: 'user' | 'assistant' | 'system';
  content: string;
  timestamp?: string;
}

export interface ChatResponse {
  response: string;
  model: string;
  model_used?: string;
  processing_time: number;
  timestamp?: string;
}
"@
Set-Content -Path "$destDir\src\types\chat.ts" -Value $chatTypesContent
Log-Migration "Created chat types" "SUCCESS"

# Create API client
if (-not (Test-Path "$destDir\src\lib")) {
    New-Item -Path "$destDir\src\lib" -ItemType Directory -Force | Out-Null
}

$apiClientContent = @"
import { ChatMessage, ChatResponse } from '@/types/chat';

const API_URL = process.env.NEXT_PUBLIC_API_URL ?? 'http://localhost:8000';

export async function sendChatMessage(
  message: string,
  history: ChatMessage[] = []
): Promise<ChatResponse> {
  const response = await fetch(`\${API_URL}/api/chat`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ message, history }),
  });

  if (!response.ok) {
    const errorData = await response.json().catch(() => ({}));
    throw new Error(
      `API error: \${response.status} \${response.statusText} \${
        errorData?.detail || ''
      }`
    );
  }

  return response.json();
}

export async function getStatus(): Promise<any> {
  const response = await fetch(`\${API_URL}/api/status`);
  
  if (!response.ok) {
    throw new Error(`API error: \${response.status} \${response.statusText}`);
  }
  
  return response.json();
}

export async function getModels(): Promise<any> {
  const response = await fetch(`\${API_URL}/api/models`);
  
  if (!response.ok) {
    throw new Error(`API error: \${response.status} \${response.statusText}`);
  }
  
  return response.json();
}

export async function selectModel(model: string): Promise<any> {
  const response = await fetch(`\${API_URL}/api/models/select`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ model }),
  });
  
  if (!response.ok) {
    throw new Error(`API error: \${response.status} \${response.statusText}`);
  }
  
  return response.json();
}
"@
Set-Content -Path "$destDir\src\lib\api-client.ts" -Value $apiClientContent
Log-Migration "Created API client" "SUCCESS"

# Create ChatComponent
$chatComponentContent = @"
'use client';

import { useState, useRef, useEffect } from 'react';
import { ChatMessage } from '@/types/chat';
import { sendChatMessage } from '@/lib/api-client';

interface ChatComponentProps {
  messages: ChatMessage[];
  setMessages: React.Dispatch<React.SetStateAction<ChatMessage[]>>;
}

export default function ChatComponent({ messages, setMessages }: ChatComponentProps) {
  const [input, setInput] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const messagesEndRef = useRef<HTMLDivElement>(null);
  
  // Scroll to bottom on new messages
  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages]);

  const handleSendMessage = async (e: React.FormEvent) => {
    e.preventDefault();
    
    if (!input.trim() || isLoading) return;
    
    const newUserMessage: ChatMessage = {
      role: 'user',
      content: input.trim(),
      timestamp: new Date().toISOString(),
    };
    
    setMessages((prev) => [...prev, newUserMessage]);
    setInput('');
    setIsLoading(true);
    
    try {
      const response = await sendChatMessage(
        newUserMessage.content,
        messages
      );
      
      const newAssistantMessage: ChatMessage = {
        role: 'assistant',
        content: response.response,
        timestamp: response.timestamp || new Date().toISOString(),
      };
      
      setMessages((prev) => [...prev, newAssistantMessage]);
    } catch (error) {
      console.error('Error sending message:', error);
      setMessages((prev) => [
        ...prev,
        {
          role: 'assistant',
          content: 'Sorry, I encountered an error. Please try again.',
          timestamp: new Date().toISOString(),
        },
      ]);
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div className="flex flex-col h-full">
      <div className="flex-1 overflow-y-auto mb-4 space-y-4 p-4 bg-white rounded-lg shadow">
        {messages.length === 0 ? (
          <div className="text-center text-gray-500 my-8">
            <p className="text-lg font-medium">Welcome to Spectra AI</p>
            <p className="mt-2">Send a message to start the conversation</p>
          </div>
        ) : (
          messages.map((message, index) => (
            <div
              key={index}
              className={`p-3 rounded-lg max-w-[85%] ${
                message.role === 'user'
                  ? 'bg-primary-100 ml-auto'
                  : 'bg-gray-100'
              }`}
            >
              <p>{message.content}</p>
              {message.timestamp && (
                <p className="text-xs text-gray-500 mt-1">
                  {new Date(message.timestamp).toLocaleTimeString()}
                </p>
              )}
            </div>
          ))
        )}
        {isLoading && (
          <div className="p-3 rounded-lg bg-gray-100 max-w-[85%]">
            <div className="flex space-x-2">
              <div className="w-2 h-2 rounded-full bg-gray-400 animate-bounce" style={{ animationDelay: '0ms' }}></div>
              <div className="w-2 h-2 rounded-full bg-gray-400 animate-bounce" style={{ animationDelay: '150ms' }}></div>
              <div className="w-2 h-2 rounded-full bg-gray-400 animate-bounce" style={{ animationDelay: '300ms' }}></div>
            </div>
          </div>
        )}
        <div ref={messagesEndRef} />
      </div>
      
      <form onSubmit={handleSendMessage} className="flex gap-2">
        <input
          type="text"
          value={input}
          onChange={(e) => setInput(e.target.value)}
          placeholder="Type your message..."
          className="flex-1 p-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-primary-500"
          disabled={isLoading}
        />
        <button
          type="submit"
          disabled={!input.trim() || isLoading}
          className="bg-primary-600 text-white px-4 py-2 rounded-md hover:bg-primary-700 focus:outline-none focus:ring-2 focus:ring-primary-500 disabled:bg-gray-300 disabled:cursor-not-allowed"
        >
          Send
        </button>
      </form>
    </div>
  );
}
"@
Set-Content -Path "$destDir\src\components\ChatComponent.tsx" -Value $chatComponentContent
Log-Migration "Created ChatComponent" "SUCCESS"

# Create README.md
$readmeContent = @"
# Spectra Web

Frontend for Spectra AI, an emotionally intelligent AI assistant.

## Features

- Next.js 14 with App Router
- TypeScript support
- Tailwind CSS for styling
- Responsive chat interface
- API client for backend communication

## Getting Started

### Prerequisites

- Node.js 16.8+ (18+ recommended)
- npm or yarn

### Installation

1. Clone the repository:

\`\`\`bash
git clone https://github.com/Vesryin/spectra-web.git
cd spectra-web
\`\`\`

2. Install dependencies:

\`\`\`bash
npm install
\`\`\`

3. Create a \`.env.local\` file based on \`.env.example\`:

\`\`\`bash
cp .env.example .env.local
\`\`\`

Update the environment variables as needed.

### Development

Start the development server:

\`\`\`bash
npm run dev
\`\`\`

The application will be available at http://localhost:3000.

### Building for Production

\`\`\`bash
npm run build
npm run start
\`\`\`

## Deployment

This project is set up for deployment on Vercel.

1. Connect your GitHub repository to Vercel
2. Configure the environment variables in Vercel's dashboard
3. Deploy

## Environment Variables

- \`NEXT_PUBLIC_API_URL\`: URL of the Spectra API backend

## Testing

\`\`\`bash
npm run test
\`\`\`

## License

All rights reserved. This is a private project.
"@
Set-Content -Path "$destDir\README.md" -Value $readmeContent
Log-Migration "Created README.md" "SUCCESS"

# Create .gitignore
$gitignoreContent = @"
# dependencies
/node_modules
/.pnp
.pnp.js

# testing
/coverage

# next.js
/.next/
/out/

# production
/build

# misc
.DS_Store
*.pem

# debug
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# local env files
.env*.local
.env

# vercel
.vercel

# typescript
*.tsbuildinfo
next-env.d.ts
"@
Set-Content -Path "$destDir\.gitignore" -Value $gitignoreContent
Log-Migration "Created .gitignore" "SUCCESS"

Log-Migration "Frontend migration completed successfully" "SUCCESS"
