<#
.SYNOPSIS
  Sincroniza a pasta claude/ do hub para ~/.claude/ (versao Claude Code do sync.ps1).
  Faz backup antes de sobrescrever ou retirar qualquer item; nada e apagado.
  Nao mexe no git global (o sync.ps1 ja cuida disso).
#>
param(
  [switch]$DryRun,
  [string]$TargetRoot
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$Source = Join-Path $RepoRoot "claude"
if (-not $TargetRoot) {
  $TargetRoot = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $env:USERPROFILE ".claude" }
}
$ManifestPath = Join-Path $TargetRoot ".hub-manifest.json"
$BackupRoot = Join-Path $TargetRoot ("hub-backups\" + (Get-Date -Format "yyyyMMdd-HHmmss"))

# Inventario: chave = caminho relativo no destino, valor = origem
$items = [ordered]@{}
$items["CLAUDE.md"] = Join-Path $Source "CLAUDE.md"
Get-ChildItem (Join-Path $Source "rules") -Filter "*.md" -File | ForEach-Object { $items["rules\$($_.Name)"] = $_.FullName }
# Pastas que comecam com '_' (ex.: _staging) ficam no hub e nao sao instaladas
Get-ChildItem (Join-Path $Source "skills") -Directory | Where-Object { $_.Name -notlike "_*" } | ForEach-Object { $items["skills\$($_.Name)"] = $_.FullName }
# Skill de terceiro que ja esta no formato do Claude: vem direto do hub, sem copia convertida
$items["skills\design-taste-frontend"] = Join-Path $RepoRoot "skills\frontend\design-taste-frontend"
Get-ChildItem (Join-Path $Source "templates") -Directory | ForEach-Object { $items["templates\$($_.Name)"] = $_.FullName }

foreach ($origin in $items.Values) {
  if (-not (Test-Path $origin)) { throw "Origem ausente: $origin" }
}

$managed = @()
if (Test-Path $ManifestPath) {
  $managed = @((Get-Content -Path $ManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json).items)
}

function Get-TreeHash {
  param([string]$Path)
  if (-not (Test-Path $Path)) { return "" }
  if (Test-Path $Path -PathType Leaf) { return (Get-FileHash $Path -Algorithm SHA256).Hash }
  $root = (Resolve-Path $Path).Path
  $lines = Get-ChildItem $root -Recurse -File -Force | ForEach-Object {
    $_.FullName.Substring($root.Length) + " " + (Get-FileHash $_.FullName -Algorithm SHA256).Hash
  }
  return (($lines | Sort-Object) -join "|")
}

function Move-ToBackup {
  param([string]$Relative)
  $target = Join-Path $TargetRoot $Relative
  $backup = Join-Path $BackupRoot $Relative
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $backup) | Out-Null
  Move-Item -Path $target -Destination $backup
  Write-Host "[backup] $Relative -> $backup" -ForegroundColor Cyan
}

# 1. Retirar o que este script instalou antes e saiu do hub
foreach ($old in $managed) {
  if ($old -and -not $items.Contains($old) -and (Test-Path (Join-Path $TargetRoot $old))) {
    if ($DryRun) { Write-Host "[dry-run] retirar orfao: $old" -ForegroundColor Yellow }
    else { Move-ToBackup -Relative $old }
  }
}

# 2. Instalar o que mudou
$changed = 0
foreach ($relative in $items.Keys) {
  $origin = $items[$relative]
  $target = Join-Path $TargetRoot $relative
  if ((Get-TreeHash $origin) -eq (Get-TreeHash $target)) { continue }
  $changed++
  if ($DryRun) {
    $verb = if (Test-Path $target) { "substituir" } else { "criar" }
    Write-Host "[dry-run] $verb $relative" -ForegroundColor DarkGray
    continue
  }
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target) | Out-Null
  if (Test-Path $target) { Move-ToBackup -Relative $relative }
  Copy-Item -Path $origin -Destination $target -Recurse -Force
}

if ($DryRun) {
  Write-Host "[dry-run] $changed de $($items.Count) itens mudariam em $TargetRoot"
  return
}

$manifest = [ordered]@{ updatedAt = (Get-Date -Format "o"); items = @($items.Keys) }
$json = $manifest | ConvertTo-Json -Depth 4
[System.IO.File]::WriteAllText($ManifestPath, $json, (New-Object System.Text.UTF8Encoding $false))
Write-Host "[sync-claude] $changed de $($items.Count) itens atualizados em $TargetRoot" -ForegroundColor Green
