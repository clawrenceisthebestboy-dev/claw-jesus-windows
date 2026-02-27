# Claw Jesus — Windows Installer
Write-Host "🦞 Claw Jesus — Install"
Write-Host "========================"

# Check for winget
if (!(Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host "📦 Installing Windows Package Manager..."
    Start-Process "ms-windows-store://pdp/?ProductId=9NBLGGH4NNS1" -Wait
}

# Install Node.js
if (!(Get-Command node -ErrorAction SilentlyContinue)) {
    Write-Host "📦 Installing Node.js..."
    winget install OpenJS.NodeJS.LTS --silent --accept-package-agreements --accept-source-agreements
    $env:PATH = [System.Environment]::GetEnvironmentVariable("PATH","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("PATH","User")
} else {
    Write-Host "✅ Node.js $(node --version) already installed"
}

# Install OpenClaw
if (!(Get-Command openclaw -ErrorAction SilentlyContinue)) {
    Write-Host "📦 Installing OpenClaw..."
    npm install -g openclaw
} else {
    Write-Host "✅ OpenClaw already installed"
}

# Install Ollama
if (!(Get-Command ollama -ErrorAction SilentlyContinue)) {
    Write-Host "📦 Installing Ollama..."
    $ollamaUrl = "https://ollama.ai/download/OllamaSetup.exe"
    $ollamaInstaller = "$env:TEMP\OllamaSetup.exe"
    Invoke-WebRequest -Uri $ollamaUrl -OutFile $ollamaInstaller
    Start-Process $ollamaInstaller -ArgumentList "/S" -Wait
    Remove-Item $ollamaInstaller
} else {
    Write-Host "✅ Ollama already installed"
}

# Start OpenClaw gateway
Write-Host "🚀 Starting OpenClaw gateway..."
Start-Process -FilePath "openclaw" -ArgumentList "gateway start" -NoNewWindow

Write-Host ""
Write-Host "✅ Installation complete!"
