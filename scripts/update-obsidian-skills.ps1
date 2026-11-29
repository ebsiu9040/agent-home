# Pulls the official Obsidian skills (github.com/obsidianmd/obsidian-skills) and
# mirrors them into skills/ as real folders, so Claude, Codex and Antigravity all
# see them. Safe to run again. ASCII only (PowerShell 5.1).
# A weekly Windows task "agent-home obsidian-skills update" runs this file.
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'targets.ps1')

$Vendor   = Join-Path $RepoRoot 'vendor\obsidian-skills'
$SrcRoot  = Join-Path $Vendor 'plugins\obsidian\skills'
$LogFile  = Join-Path $RepoRoot 'docs\obsidian-skills-update-log.md'
$RepoUrl  = 'https://github.com/obsidianmd/obsidian-skills.git'
$Stamp    = Get-Date -Format 'yyyy-MM-dd HH:mm'

function Invoke-Git { & git @args; if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') failed ($LASTEXITCODE)" } }

if (-not (Test-Path -LiteralPath (Join-Path $Vendor '.git'))) {
  New-Item -ItemType Directory -Force -Path (Split-Path $Vendor) | Out-Null
  Invoke-Git clone -q $RepoUrl $Vendor
  $old = ''
} else {
  $old = (& git -C $Vendor rev-parse HEAD).Trim()
  Invoke-Git -C $Vendor pull -q --ff-only
}
$new = (& git -C $Vendor rev-parse HEAD).Trim()
if (-not (Test-Path -LiteralPath $LogFile)) { $old = '' }  # first run: log as first install

# Mirror each skill folder into skills/<name>.
$names = @(Get-ChildItem -LiteralPath $SrcRoot -Directory |
  Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') } |
  ForEach-Object { $_.Name })
foreach ($name in $names) {
  $dst = Join-Path $SkillsRoot $name
  & robocopy (Join-Path $SrcRoot $name) $dst /MIR /NJH /NJS /NFL /NDL /NP | Out-Null
  if ($LASTEXITCODE -ge 8) { throw "robocopy failed for $name ($LASTEXITCODE)" }
}

# Junctions for tools that use them (Antigravity reads skills/ via skills.json).
foreach ($t in $SkillTargets) {
  if ($t.Mode -ne 'junction') { continue }
  New-Item -ItemType Directory -Force -Path $t.Dir | Out-Null
  foreach ($name in $names) {
    $link = Join-Path $t.Dir $name
    if (-not (Test-Path -LiteralPath $link)) {
      New-Item -ItemType Junction -Path $link -Target (Join-Path $SkillsRoot $name) | Out-Null
    }
  }
}

# Log what changed.
if (-not (Test-Path -LiteralPath $LogFile)) {
  Set-Content -LiteralPath $LogFile -Encoding ASCII -Value @(
    '# obsidian-skills update log',
    '',
    'Written by scripts/update-obsidian-skills.ps1. Newest entry at the bottom.',
    'Source: https://github.com/obsidianmd/obsidian-skills (MIT, Steph Ango).',
    '')
}
if ($old -eq $new) {
  $entry = @("- $Stamp | no change | $($new.Substring(0,7))")
} else {
  $from = if ($old) { $old.Substring(0,7) } else { 'first install' }
  $entry = @("- $Stamp | $from -> $($new.Substring(0,7)) | skills: $($names -join ', ')")
  if ($old) {
    $files = @(& git -C $Vendor diff --stat "$old" "$new" -- plugins/obsidian/skills)
    foreach ($f in $files) { $entry += "  - $($f.Trim())" }
    $msgs = @(& git -C $Vendor log --format='%h %s' "$old..$new" -- plugins/obsidian/skills)
    foreach ($m in $msgs) { $entry += "  - commit $m" }
  }
}
Add-Content -LiteralPath $LogFile -Encoding ASCII -Value $entry

# Commit only these paths; other work in this repo is left alone.
$paths = @($names | ForEach-Object { "skills/$_" }) + 'docs/obsidian-skills-update-log.md'
Invoke-Git -C $RepoRoot add -- @paths
& git -C $RepoRoot diff --cached --quiet -- @paths
if ($LASTEXITCODE -ne 0) {
  Invoke-Git -C $RepoRoot commit -q -m "skills: sync obsidian-skills $($new.Substring(0,7))" -- @paths
}
Write-Output "obsidian-skills: $($new.Substring(0,7)), $($names.Count) skills"
