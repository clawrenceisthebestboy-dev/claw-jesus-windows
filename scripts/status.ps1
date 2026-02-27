# Claw Jesus — Status
Write-Host "🦞 Claw Jesus — Status"
Write-Host "======================="

Write-Host ""
Write-Host "[ OpenClaw ]"
if (Get-Command openclaw -ErrorAction SilentlyContinue) {
    Write-Host "✅ Installed"
    openclaw gateway status 2>$null | Select-String "Runtime:" | ForEach-Object { Write-Host "   Gateway: $_" }
} else { Write-Host "❌ Not installed" }

Write-Host ""
Write-Host "[ Node.js ]"
if (Get-Command node -ErrorAction SilentlyContinue) {
    Write-Host "✅ Installed: $(node --version)"
} else { Write-Host "❌ Not installed" }

Write-Host ""
Write-Host "[ Ollama ]"
if (Get-Command ollama -ErrorAction SilentlyContinue) {
    Write-Host "✅ Installed"
    ollama list 2>$null | Select-Object -Skip 1 | ForEach-Object { Write-Host "   - $_" }
} else { Write-Host "❌ Not installed" }

Write-Host ""
Write-Host "[ Snapshots ]"
$snapshotDir = "$env:APPDATA\ClawJesus\snapshots"
if (Test-Path $snapshotDir) {
    $count = (Get-ChildItem $snapshotDir -Directory).Count
    $latest = Get-ChildItem $snapshotDir -Directory | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    Write-Host "✅ $count snapshot(s) found"
    if ($latest) { Write-Host "   Latest: $($latest.Name)" }
} else { Write-Host "⚠️  No snapshots yet" }

Write-Host ""
Write-Host "Done."
