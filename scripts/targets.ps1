# Shared target list for install.ps1 and check-drift.ps1. ASCII only (PowerShell 5.1).
$RepoRoot   = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$SkillsRoot = Join-Path $RepoRoot 'skills'
$RulesFile  = Join-Path $RepoRoot 'AGENTS.md'
$U = $env:USERPROFILE

# Folders where each tool looks for user skills. One junction per skill goes here.
$SkillTargets = @(
  @{ Tool = 'claude';      Dir = Join-Path $U '.claude\skills' },
  @{ Tool = 'codex';       Dir = Join-Path $U '.agents\skills' },
  @{ Tool = 'antigravity'; Dir = Join-Path $U '.gemini\config\skills' }
)

# Global rule files. 'import' writes an @import line; 'copy' writes a byte copy.
$RuleTargets = @(
  @{ Tool = 'claude';      Path = Join-Path $U '.claude\CLAUDE.md';         Mode = 'import' },
  @{ Tool = 'codex';       Path = Join-Path $U '.codex\AGENTS.md';          Mode = 'copy' },
  @{ Tool = 'antigravity'; Path = Join-Path $U '.gemini\config\AGENTS.md';  Mode = 'copy' }
)
$ClaudeImportLine = '@' + ($RulesFile -replace '\\', '/')

# Old per-tool copies of skills that now live in this repo. Moved to backup by install.ps1.
$LegacyDirs = @(
  (Join-Path $U '.codex\skills'),
  (Join-Path $U '.gemini\antigravity\skills')
)
$LegacyCommandDir = Join-Path $U '.claude\commands'

$SkillNames = @(Get-ChildItem -LiteralPath $SkillsRoot -Directory |
  Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') } |
  ForEach-Object { $_.Name })

function Get-JunctionTarget([string]$Path) {
  $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
  if ($null -eq $item -or $item.LinkType -ne 'Junction') { return $null }
  return (@($item.Target)[0]) -replace '^\\\\\?\\', ''
}

# Junctions in a tool folder that point into this repo's skills/ but whose skill no longer exists.
function Get-StaleLinks([string]$Dir) {
  if (-not (Test-Path -LiteralPath $Dir)) { return @() }
  $prefix = $SkillsRoot.TrimEnd('\') + '\'
  return @(Get-ChildItem -LiteralPath $Dir -Force -Directory | ForEach-Object {
    $target = Get-JunctionTarget $_.FullName
    if ($target -and $target.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase) -and
        -not (Test-Path -LiteralPath (Join-Path $target 'SKILL.md'))) { $_.FullName }
  })
}

function Get-Sha([string]$Path) {
  return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
}
