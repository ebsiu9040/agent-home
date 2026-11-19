# Install agent-home into Claude, Codex and Antigravity. ASCII only (PowerShell 5.1).
# Usage:  powershell -ExecutionPolicy Bypass -File scripts\install.ps1 [-DryRun]
# Safe to run again: correct junctions and identical files are left alone.
# Anything replaced is moved (never deleted) to %USERPROFILE%\.agent-home-backup\<time>.
param([switch]$DryRun)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'targets.ps1')

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$BackupRoot = Join-Path $U ".agent-home-backup\$stamp"
$changes = 0

function Say([string]$msg) { if ($DryRun) { Write-Host "[dry-run] $msg" } else { Write-Host $msg } }

function Move-ToBackup([string]$Path, [string]$Label) {
  $dest = Join-Path $BackupRoot $Label
  Say "backup  $Path -> $dest"
  if (-not $DryRun) {
    New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
    Move-Item -LiteralPath $Path -Destination $dest
  }
}

function Remove-Junction([string]$Path) {
  Say "unlink  $Path"
  # Deletes only the junction itself, never the folder it points to.
  if (-not $DryRun) { [System.IO.Directory]::Delete($Path, $false) }
}

# 1. Skills: one junction per skill in each tool folder.
foreach ($t in $SkillTargets) {
  if (-not (Test-Path -LiteralPath $t.Dir)) {
    Say "mkdir   $($t.Dir)"
    if (-not $DryRun) { New-Item -ItemType Directory -Force -Path $t.Dir | Out-Null }
    $changes++
  }
  foreach ($name in $SkillNames) {
    $src = Join-Path $SkillsRoot $name
    $dst = Join-Path $t.Dir $name
    $current = Get-JunctionTarget $dst
    if ($current -and ((Resolve-Path -LiteralPath $current).Path -eq $src)) { continue }
    if ($current) { Remove-Junction $dst }
    elseif (Test-Path -LiteralPath $dst) { Move-ToBackup $dst "$($t.Tool)-skills\$name" }
    Say "link    $dst -> $src"
    if (-not $DryRun) { New-Item -ItemType Junction -Path $dst -Target $src | Out-Null }
    $changes++
  }
}

# 1b. Links to skills that were deleted from this repo.
foreach ($t in $SkillTargets) {
  foreach ($stale in (Get-StaleLinks $t.Dir)) { Remove-Junction $stale; $changes++ }
}

# 2. Old copies of the same skills in legacy folders.
foreach ($dir in $LegacyDirs) {
  if (-not (Test-Path -LiteralPath $dir)) { continue }
  foreach ($name in $SkillNames) {
    $old = Join-Path $dir $name
    if (Test-Path -LiteralPath $old) {
      Move-ToBackup $old ("legacy-" + (Split-Path (Split-Path $dir) -Leaf).TrimStart('.') + "-skills\$name")
      $changes++
    }
  }
}
foreach ($name in $SkillNames) {
  $old = Join-Path $LegacyCommandDir "$name.md"
  if (Test-Path -LiteralPath $old) { Move-ToBackup $old "claude-commands\$name.md"; $changes++ }
}

# 3. Global rules (modes are described in targets.ps1).
foreach ($r in $RuleTargets) {
  $parent = Split-Path $r.Path
  if (-not (Test-Path -LiteralPath $parent)) {
    Say "mkdir   $parent"
    if (-not $DryRun) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
  }
  if ($r.Mode -eq 'import') {
    $want = $ClaudeImportLine + "`n"
    $have = if (Test-Path -LiteralPath $r.Path) { [IO.File]::ReadAllText($r.Path) } else { $null }
    if ($have -eq $want) { continue }
    if ($null -ne $have) { Move-ToBackup $r.Path "$($r.Tool)-rules\$(Split-Path $r.Path -Leaf)" }
    Say "write   $($r.Path) ($ClaudeImportLine)"
    if (-not $DryRun) { [IO.File]::WriteAllText($r.Path, $want, (New-Object Text.UTF8Encoding($false))) }
  } elseif ($r.Mode -eq 'concat') {
    $want = Get-ConcatText @($RulesFile, $r.Extra)
    if ((Test-Path -LiteralPath $r.Path) -and ((Get-Sha $r.Path) -eq (Get-TextSha $want))) { continue }
    if (Test-Path -LiteralPath $r.Path) { Move-ToBackup $r.Path "$($r.Tool)-rules\$(Split-Path $r.Path -Leaf)" }
    Say "concat  $RulesFile + $($r.Extra) -> $($r.Path)"
    if (-not $DryRun) { [IO.File]::WriteAllText($r.Path, $want, $Utf8NoBom) }
  } else {
    if ((Test-Path -LiteralPath $r.Path) -and ((Get-Sha $r.Path) -eq (Get-Sha $RulesFile))) { continue }
    if (Test-Path -LiteralPath $r.Path) { Move-ToBackup $r.Path "$($r.Tool)-rules\$(Split-Path $r.Path -Leaf)" }
    Say "copy    $RulesFile -> $($r.Path)"
    if (-not $DryRun) { Copy-Item -LiteralPath $RulesFile -Destination $r.Path }
  }
  $changes++
}

if ($changes -eq 0) { Write-Host 'install: nothing to change' }
else { Write-Host "install: $changes change(s)$(if ($DryRun) { ' planned' })" }
