# Claw Jesus — Snapshot
Write-Host "🦞 Claw Jesus — Save Snapshot"
Write-Host "=============================="

$timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$snapshotDir = "$env:APPDATA\ClawJesus\snapshots\snapshot_$timestamp"
New-Item -ItemType Directory -Force -Path $snapshotDir | Out-Null

# Capture OpenClaw config
$oclawPath = "$env:USERPROFILE\.openclaw"
if (Test-Path $oclawPath) {
    Write-Host "📸 Capturing OpenClaw config..."
    Copy-Item -Path $oclawPath -Destination "$snapshotDir\openclaw" -Recurse -Exclude "*.log"
    Write-Host "✅ OpenClaw config saved"
} else {
    Write-Host "⚠️  OpenClaw config not found"
}

# npm globals
Write-Host "📸 Capturing npm global packages..."
npm list -g --depth=0 2>$null | Out-File "$snapshotDir\npm-globals.txt"
Write-Host "✅ npm globals saved"

# Ollama models
if (Get-Command ollama -ErrorAction SilentlyContinue) {
    Write-Host "📸 Capturing Ollama models..."
    ollama list 2>$null | Out-File "$snapshotDir\ollama-models.txt"
    Write-Host "✅ Ollama models saved"
}

# Metadata
"timestamp=$timestamp" | Out-File "$snapshotDir\meta.txt"
"node_version=$(node --version 2>$null)" | Add-Content "$snapshotDir\meta.txt"

Write-Host ""
Write-Host "✅ Snapshot saved to: $snapshotDir"
