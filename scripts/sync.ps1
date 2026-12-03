<#
.SYNOPSIS
  Sincroniza GEMINI.md, rules/, skills/ (achatando categorias) e plugins/ do repo central para ~/.gemini/.
#>
$ErrorActionPreference = "Stop"

$RepoRoot   = Split-Path -Parent $PSScriptRoot
$GeminiRoot = Join-Path $env:USERPROFILE ".gemini"
$ConfigRoot = Join-Path $GeminiRoot "config"
$RulesDst     = Join-Path $ConfigRoot "rules"
$SkillsDst    = Join-Path $ConfigRoot "skills"
$PluginsDst   = Join-Path $ConfigRoot "plugins"
$TemplatesDst = Join-Path $ConfigRoot "templates"

New-Item -ItemType Directory -Force -Path $RulesDst, $SkillsDst, $PluginsDst, $TemplatesDst | Out-Null

# 1. GEMINI.md global
Copy-Item (Join-Path $RepoRoot "GEMINI.md") (Join-Path $GeminiRoot "GEMINI.md") -Force

# 2. Rules condicionais
Get-ChildItem (Join-Path $RepoRoot "rules") -Filter "*.md" -File | ForEach-Object {
  Copy-Item $_.FullName (Join-Path $RulesDst $_.Name) -Force
}

# 3. Skills (achata skills/<categoria>/<nome> -> ~/.gemini/config/skills/<nome>)
$skillsSrc = Join-Path $RepoRoot "skills"
Get-ChildItem $skillsSrc -Directory | ForEach-Object {
  $categoryDir = $_
  Get-ChildItem $categoryDir.FullName -Directory | ForEach-Object {
    $skillDir = $_
    $target = Join-Path $SkillsDst $skillDir.Name
    if (Test-Path $target) { Remove-Item $target -Recurse -Force }
    Copy-Item $skillDir.FullName $target -Recurse -Force
  }
}

# 4. Plugins customizados
$pluginsSrc = Join-Path $RepoRoot "plugins"
if (Test-Path $pluginsSrc) {
  Get-ChildItem $pluginsSrc -Directory | ForEach-Object {
    $target = Join-Path $PluginsDst $_.Name
    if (Test-Path $target) { Remove-Item $target -Recurse -Force }
    Copy-Item $_.FullName $target -Recurse -Force
  }
}

# 5. Templates de projeto (presets .agents/)
$templatesSrc = Join-Path $RepoRoot "templates"
if (Test-Path $templatesSrc) {
  Get-ChildItem $templatesSrc -Directory | ForEach-Object {
    $target = Join-Path $TemplatesDst $_.Name
    if (Test-Path $target) { Remove-Item $target -Recurse -Force }
    Copy-Item $_.FullName $target -Recurse -Force
  }
}

Write-Host "[sync] Concluido: GEMINI.md, rules, skills, plugins e templates sincronizados em $GeminiRoot" -ForegroundColor Green
