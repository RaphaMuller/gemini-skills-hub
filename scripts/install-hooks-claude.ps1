<#
.SYNOPSIS
  Instala hooks post-commit e post-merge que rodam os dois syncs (Gemini e Claude).
  Substitui os hooks do install-hooks.ps1; rodar so se quiser a automacao.
#>
$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$HooksDir = Join-Path $RepoRoot ".git\hooks"

$hookBody = @"
#!/bin/sh
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "./scripts/sync.ps1"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "./scripts/sync-claude.ps1"
"@

foreach ($hook in @("post-commit", "post-merge")) {
  $path = Join-Path $HooksDir $hook
  if (Test-Path $path) { Copy-Item $path "$path.bak" -Force }
  Set-Content -Path $path -Value $hookBody -NoNewline -Encoding ASCII
}

Write-Host "[hooks] post-commit e post-merge instalados em $HooksDir" -ForegroundColor Green
