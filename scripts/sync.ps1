<#
.SYNOPSIS
  Sincroniza GEMINI.md, rules/, skills/ (achatando categorias), plugins/ e templates/ do repo central para ~/.gemini/,
  com backup automático de GEMINI.md, arquivamento de duplicatas globais legadas e remoção segura de órfãos via manifesto.
#>
param(
  [switch]$DryRun
)

$ErrorActionPreference = "Stop"

$RepoRoot     = Split-Path -Parent $PSScriptRoot
$GeminiRoot   = Join-Path $env:USERPROFILE ".gemini"
$ConfigRoot   = Join-Path $GeminiRoot "config"
$BackupsRoot  = Join-Path $GeminiRoot "backups"
$RulesDst     = Join-Path $ConfigRoot "rules"
$SkillsDst    = Join-Path $ConfigRoot "skills"
$PluginsDst   = Join-Path $ConfigRoot "plugins"
$TemplatesDst = Join-Path $ConfigRoot "templates"
$ManifestPath = Join-Path $ConfigRoot ".hub-manifest.json"
$Timestamp    = Get-Date -Format "yyyyMMdd-HHmmss"

if (-not $DryRun) {
  New-Item -ItemType Directory -Force -Path $RulesDst, $SkillsDst, $PluginsDst, $TemplatesDst, $BackupsRoot | Out-Null
}

function Backup-IfExists {
  param(
    [string]$FilePath,
    [string]$Label
  )
  if (Test-Path $FilePath) {
    $destName = "${Timestamp}_${Label}_$(Split-Path -Leaf $FilePath)"
    $destPath = Join-Path $BackupsRoot $destName
    if ($DryRun) {
      Write-Host "[dry-run] backup: $FilePath -> $destPath" -ForegroundColor DarkGray
    } else {
      Copy-Item -Path $FilePath -Destination $destPath -Force
      Write-Host "[backup] salvo em $destPath" -ForegroundColor Cyan
    }
  }
}

function Move-LegacyDuplicateToBackup {
  param(
    [string]$FilePath,
    [string]$Label
  )
  if (Test-Path $FilePath) {
    $destName = "${Timestamp}_legacy_${Label}_$(Split-Path -Leaf $FilePath)"
    $destPath = Join-Path $BackupsRoot $destName
    if ($DryRun) {
      Write-Host "[dry-run] arquivar duplicata legada: $FilePath -> $destPath" -ForegroundColor Yellow
    } else {
      Move-Item -Path $FilePath -Destination $destPath -Force
      Write-Host "[cleanup] duplicata legada movida para $destPath" -ForegroundColor Yellow
    }
  }
}

# 0. Coletar inventário atual do hub
$currentRules = @(Get-ChildItem (Join-Path $RepoRoot "rules") -Filter "*.md" -File | Select-Object -ExpandProperty Name | Sort-Object)

$currentSkills = @()
$skillMap = @{}
$skillsSrc = Join-Path $RepoRoot "skills"
Get-ChildItem $skillsSrc -Directory | ForEach-Object {
  Get-ChildItem $_.FullName -Directory | ForEach-Object {
    $currentSkills += $_.Name
    $skillMap[$_.Name] = $_.FullName
  }
}
$currentSkills = @($currentSkills | Sort-Object -Unique)

$pluginsSrc = Join-Path $RepoRoot "plugins"
$currentPlugins = if (Test-Path $pluginsSrc) {
  @(Get-ChildItem $pluginsSrc -Directory | Select-Object -ExpandProperty Name | Sort-Object)
} else { @() }

$templatesSrc = Join-Path $RepoRoot "templates"
$currentTemplates = if (Test-Path $templatesSrc) {
  @(Get-ChildItem $templatesSrc -Directory | Select-Object -ExpandProperty Name | Sort-Object)
} else { @() }

# 1. Limpar apenas órfãos rastreados pelo manifesto anterior (preserva skills/plugins externos)
if (Test-Path $ManifestPath) {
  $prev = Get-Content -Path $ManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json

  foreach ($oldRule in @($prev.rules)) {
    if ($oldRule -and ($currentRules -notcontains $oldRule)) {
      $orphan = Join-Path $RulesDst $oldRule
      if (Test-Path $orphan) {
        if ($DryRun) { Write-Host "[dry-run] remover rule orfa: $orphan" -ForegroundColor Yellow }
        else { Remove-Item $orphan -Force; Write-Host "[orphan] rule removida: $oldRule" -ForegroundColor Yellow }
      }
    }
  }

  foreach ($oldSkill in @($prev.skills)) {
    if ($oldSkill -and ($currentSkills -notcontains $oldSkill)) {
      $orphan = Join-Path $SkillsDst $oldSkill
      if (Test-Path $orphan) {
        if ($DryRun) { Write-Host "[dry-run] remover skill orfa: $orphan" -ForegroundColor Yellow }
        else { Remove-Item $orphan -Recurse -Force; Write-Host "[orphan] skill removida: $oldSkill" -ForegroundColor Yellow }
      }
    }
  }

  foreach ($oldPlugin in @($prev.plugins)) {
    if ($oldPlugin -and ($currentPlugins -notcontains $oldPlugin)) {
      $orphan = Join-Path $PluginsDst $oldPlugin
      if (Test-Path $orphan) {
        if ($DryRun) { Write-Host "[dry-run] remover plugin orfao: $orphan" -ForegroundColor Yellow }
        else { Remove-Item $orphan -Recurse -Force; Write-Host "[orphan] plugin removido: $oldPlugin" -ForegroundColor Yellow }
      }
    }
  }

  foreach ($oldTpl in @($prev.templates)) {
    if ($oldTpl -and ($currentTemplates -notcontains $oldTpl)) {
      $orphan = Join-Path $TemplatesDst $oldTpl
      if (Test-Path $orphan) {
        if ($DryRun) { Write-Host "[dry-run] remover template orfao: $orphan" -ForegroundColor Yellow }
        else { Remove-Item $orphan -Recurse -Force; Write-Host "[orphan] template removido: $oldTpl" -ForegroundColor Yellow }
      }
    }
  }
}

# Limpeza de duplicatas globais legadas conhecidas fora do contrato do hub
Move-LegacyDuplicateToBackup -FilePath (Join-Path $ConfigRoot "AGENTS.md") -Label "config"
Move-LegacyDuplicateToBackup -FilePath (Join-Path $RulesDst "globalrules.md") -Label "rules"
Move-LegacyDuplicateToBackup -FilePath (Join-Path $RulesDst "frontend-layout.md") -Label "rules"
$legacyCedillaSkill = Join-Path $SkillsDst "amoleça"
if (Test-Path $legacyCedillaSkill) {
  Move-LegacyDuplicateToBackup -FilePath $legacyCedillaSkill -Label "skills"
}

# 2. GEMINI.md global (com backup prévio somente quando houver diferença)
$srcGemini = Join-Path $RepoRoot "GEMINI.md"
$dstGemini = Join-Path $GeminiRoot "GEMINI.md"
if (Test-Path $dstGemini) {
  $srcHash = (Get-FileHash $srcGemini -Algorithm SHA256).Hash
  $dstHash = (Get-FileHash $dstGemini -Algorithm SHA256).Hash
  if ($srcHash -ne $dstHash) {
    Backup-IfExists -FilePath $dstGemini -Label "root"
  }
}
if ($DryRun) {
  Write-Host "[dry-run] sync GEMINI.md -> $dstGemini" -ForegroundColor DarkGray
} else {
  Copy-Item $srcGemini $dstGemini -Force
}

# 3. Rules modulares
foreach ($ruleName in $currentRules) {
  $src = Join-Path (Join-Path $RepoRoot "rules") $ruleName
  $dst = Join-Path $RulesDst $ruleName
  if ($DryRun) { Write-Host "[dry-run] sync rule: $ruleName" -ForegroundColor DarkGray }
  else { Copy-Item $src $dst -Force }
}

# 4. Skills (achata skills/<categoria>/<nome> -> ~/.gemini/config/skills/<nome>)
foreach ($skillName in $currentSkills) {
  $src = $skillMap[$skillName]
  $dst = Join-Path $SkillsDst $skillName
  if ($DryRun) {
    Write-Host "[dry-run] sync skill: $skillName" -ForegroundColor DarkGray
  } else {
    if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
    Copy-Item $src $dst -Recurse -Force
  }
}

# 5. Plugins customizados
foreach ($pluginName in $currentPlugins) {
  $src = Join-Path $pluginsSrc $pluginName
  $dst = Join-Path $PluginsDst $pluginName
  if ($DryRun) {
    Write-Host "[dry-run] sync plugin: $pluginName" -ForegroundColor DarkGray
  } else {
    if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
    Copy-Item $src $dst -Recurse -Force
  }
}

# 6. Templates de projeto (presets AGENTS.md + .agents/)
foreach ($tplName in $currentTemplates) {
  $src = Join-Path $templatesSrc $tplName
  $dst = Join-Path $TemplatesDst $tplName
  if ($DryRun) {
    Write-Host "[dry-run] sync template: $tplName" -ForegroundColor DarkGray
  } else {
    if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
    Copy-Item $src $dst -Recurse -Force
  }
}

# 7. Garantir .gitignore_global configurado para ignorar arquivos locais do hub nos projetos
$globalExcludes = (git config --global core.excludesfile 2>$null)
if (-not $globalExcludes) {
  $globalExcludes = Join-Path $env:USERPROFILE ".gitignore_global"
  if ($DryRun) {
    Write-Host "[dry-run] git config --global core.excludesfile $globalExcludes" -ForegroundColor DarkGray
  } else {
    git config --global core.excludesfile $globalExcludes
    Write-Host "[git] core.excludesfile configurado em $globalExcludes" -ForegroundColor Cyan
  }
} else {
  $globalExcludes = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($globalExcludes.Replace("~", $env:USERPROFILE))
}

$ignorePatterns = @("AGENTS.md", ".agents/", "GEMINI.md")
$existingLines = if (Test-Path $globalExcludes) {
  @(Get-Content -Path $globalExcludes -Encoding UTF8 | ForEach-Object { $_.Trim() })
} else { @() }

$missingPatterns = @($ignorePatterns | Where-Object { $existingLines -notcontains $_ })
if ($missingPatterns.Count -gt 0) {
  if ($DryRun) {
    Write-Host "[dry-run] adicionar ao $($globalExcludes): $($missingPatterns -join ', ')" -ForegroundColor DarkGray
  } else {
    if (-not (Test-Path $globalExcludes)) {
      New-Item -ItemType File -Path $globalExcludes -Force | Out-Null
    }
    $toAppend = @()
    if ($existingLines.Count -eq 0) {
      $toAppend += "# Antigravity / gemini-skills-hub"
    }
    $toAppend += $missingPatterns
    Add-Content -Path $globalExcludes -Value $toAppend -Encoding UTF8
    Write-Host "[git] padrões adicionados em $($globalExcludes): $($missingPatterns -join ', ')" -ForegroundColor Cyan
  }
}

# 8. Salvar manifesto atualizado
$manifest = [ordered]@{
  updatedAt = (Get-Date -Format "o")
  rules     = $currentRules
  skills    = $currentSkills
  plugins   = $currentPlugins
  templates = $currentTemplates
}

if ($DryRun) {
  Write-Host "[dry-run] gravar manifesto em $ManifestPath" -ForegroundColor DarkGray
} else {
  $json = $manifest | ConvertTo-Json -Depth 4
  [System.IO.File]::WriteAllText($ManifestPath, $json, (New-Object System.Text.UTF8Encoding $false))
  Write-Host "[sync] Concluido: GEMINI.md, $($currentRules.Count) rules, $($currentSkills.Count) skills, $($currentPlugins.Count) plugins e $($currentTemplates.Count) templates sincronizados em $GeminiRoot" -ForegroundColor Green
}
