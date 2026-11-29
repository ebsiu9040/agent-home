# Pulls the official Obsidian skills (github.com/obsidianmd/obsidian-skills) into
# vendor/obsidian-skills (git-ignored) and links them to every tool, without
# copying them into skills/. Safe to run again. ASCII only (PowerShell 5.1).
#   Claude, Codex: one junction per skill, pointing into vendor/.
#   Antigravity:   skills.json gets a second entry (see Get-SkillsJsonText).
# A weekly Windows task "agent-home obsidian-skills update" runs this file.
$ErrorActionPreference = 'Stop'
$Vendor  = Join-Path (Resolve-Path (Join-Path $PSScriptRoot '..')).Path 'vendor\obsidian-skills'
$RepoUrl = 'https://github.com/obsidianmd/obsidian-skills.git'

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

# Load targets after the clone so $ExtraSkillRoots sees the vendor folder.
. (Join-Path $PSScriptRoot 'targets.ps1')
$SrcRoot = Join-Path $Vendor 'plugins\obsidian\skills'
$LogFile = Join-Path $RepoRoot 'docs\obsidian-skills-update-log.md'
$Stamp   = Get-Date -Format 'yyyy-MM-dd HH:mm'
$names = @(Get-ChildItem -LiteralPath $SrcRoot -Directory |
  Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') } |
  ForEach-Object { $_.Name })

foreach ($t in $SkillTargets) {
  if ($t.Mode -eq 'junction') {
    New-Item -ItemType Directory -Force -Path $t.Dir | Out-Null
    foreach ($name in $names) {
      $link = Join-Path $t.Dir $name
      $want = Join-Path $SrcRoot $name
      $cur  = Get-JunctionTarget $link
      if ($cur -and $cur -ne $want) { [IO.Directory]::Delete($link, $false); $cur = $null }
      if (-not $cur -and -not (Test-Path -LiteralPath $link)) {
        New-Item -ItemType Junction -Path $link -Target $want | Out-Null
      }
    }
  } elseif ($t.Mode -eq 'json') {
    $text = Get-SkillsJsonText $SkillsRoot
    if (-not ((Test-Path -LiteralPath $t.Path) -and ((Get-Sha $t.Path) -eq (Get-TextSha $text)))) {
      [IO.File]::WriteAllText($t.Path, $text, $Utf8NoBom)
    }
  }
}

# Log what changed (only when the source moved).
if (-not (Test-Path -LiteralPath $LogFile)) {
  Set-Content -LiteralPath $LogFile -Encoding ASCII -Value @(
    '# obsidian-skills update log', '',
    'Written by scripts/update-obsidian-skills.ps1. Newest entry at the bottom.',
    'Source: https://github.com/obsidianmd/obsidian-skills (MIT, Steph Ango).', '')
}
if ($old -ne $new) {
  $from = if ($old) { $old.Substring(0,7) } else { 'fresh clone' }
  $entry = @("- $Stamp | $from -> $($new.Substring(0,7)) | skills: $($names -join ', ')")
  if ($old) {
    foreach ($f in @(& git -C $Vendor diff --stat "$old" "$new" -- plugins/obsidian/skills)) { $entry += "  - $($f.Trim())" }
    foreach ($m in @(& git -C $Vendor log --format='%h %s' "$old..$new" -- plugins/obsidian/skills)) { $entry += "  - commit $m" }
  }
  Add-Content -LiteralPath $LogFile -Encoding ASCII -Value $entry
  $rel = 'docs/obsidian-skills-update-log.md'
  Invoke-Git -C $RepoRoot add -- $rel
  Invoke-Git -C $RepoRoot commit -q -m "docs: obsidian-skills now at $($new.Substring(0,7))" -- $rel
}
Write-Output "obsidian-skills: $($new.Substring(0,7)), $($names.Count) skills"
