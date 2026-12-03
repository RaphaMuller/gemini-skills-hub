<#
.SYNOPSIS
  Instala git hooks (post-commit e post-merge) para rodar scripts/sync.ps1 automaticamente.
#>
$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$HooksDir = Join-Path $RepoRoot ".git\hooks"

$hookBody = @"
#!/bin/sh
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "./scripts/sync.ps1"
"@

foreach ($hook in @("post-commit", "post-merge")) {
  $path = Join-Path $HooksDir $hook
  Set-Content -Path $path -Value $hookBody -NoNewline -Encoding ASCII
}

Write-Host "[hooks] post-commit e post-merge instalados em $HooksDir" -ForegroundColor Green
