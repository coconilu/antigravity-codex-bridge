param(
    [switch]$IncludeRouter
)

$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$targetBase = Join-Path $HOME ".gemini\config\plugins"
New-Item -ItemType Directory -Force -Path $targetBase | Out-Null

function Install-PluginDir {
    param(
        [string]$SourceDir,
        [string]$PluginName
    )
    $dest = Join-Path $targetBase $PluginName
    if (Test-Path $dest) {
        Remove-Item -Recurse -Force $dest
    }
    Copy-Item -Recurse -Force $SourceDir $dest
    Write-Host "[OK] Installed plugin '$PluginName' -> $dest" -ForegroundColor Green
}

Install-PluginDir -SourceDir (Join-Path $scriptRoot "plugins\codex-bridge") -PluginName "codex-bridge"

if ($IncludeRouter) {
    Install-PluginDir -SourceDir (Join-Path $scriptRoot "examples\smart-model-router") -PluginName "smart-model-router"
}

Write-Host ""
Write-Host "Checking local Codex CLI..." -ForegroundColor Cyan
if (Get-Command codex -ErrorAction SilentlyContinue) {
    codex --version
    codex login status
} else {
    Write-Warning "'codex' was not found in PATH. Install OpenAI Codex CLI and run 'codex login' before using codex-bridge."
}
