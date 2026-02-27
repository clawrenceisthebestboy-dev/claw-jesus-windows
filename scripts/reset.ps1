# Claw Jesus — Reset
Write-Host "🦞 Claw Jesus — Reset"
Write-Host "======================"

$snapshotDir = "$env:APPDATA\ClawJesus\snapshots"
$latest = Get-ChildItem $snapshotDir -Directory -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1

if (!$latest) {
    Write-Host "❌ No snapshot found. Run 'Save Snapshot' first."
    exit 1
}
Write-Host "📂 Using snapshot: $($latest.Name)"

# Stop OpenClaw
Write-Host "🛑 Stopping OpenClaw gateway..."
openclaw gateway stop 2>$null

# Uninstall OpenClaw
if (Get-Command openclaw -ErrorAction SilentlyContinue) {
    Write-Host "🗑  Uninstalling OpenClaw..."
    npm uninstall -g openclaw 2>$null
}

# Remove OpenClaw data
$oclawPath = "$env:USERPROFILE\.openclaw"
if (Test-Path $oclawPath) {
    Write-Host "🗑  Removing OpenClaw data..."
    Remove-Item -Recurse -Force $oclawPath
}

# Stop and remove Ollama
Write-Host "🛑 Stopping Ollama..."
Get-Process -Name "ollama" -ErrorAction SilentlyContinue | Stop-Process -Force
$ollamaData = "$env:USERPROFILE\.ollama"
if (Test-Path $ollamaData) { Remove-Item -Recurse -Force $ollamaData }

# Restore configs
Write-Host "♻️  Restoring OpenClaw config..."
$oclawBackup = "$($latest.FullName)\openclaw"
if (Test-Path $oclawBackup) {
    Copy-Item -Path $oclawBackup -Destination $oclawPath -Recurse
    Write-Host "✅ OpenClaw config restored"
}

# Reinstall
Write-Host "📦 Reinstalling OpenClaw..."
npm install -g openclaw

Write-Host "📦 Reinstalling Ollama..."
$ollamaUrl = "https://ollama.ai/download/OllamaSetup.exe"
$installer = "$env:TEMP\OllamaSetup.exe"
Invoke-WebRequest -Uri $ollamaUrl -OutFile $installer
Start-Process $installer -ArgumentList "/S" -Wait
Remove-Item $installer

Write-Host "🚀 Starting OpenClaw gateway..."
Start-Process -FilePath "openclaw" -ArgumentList "gateway start" -NoNewWindow

Write-Host ""
Write-Host "✅ Reset complete!"
