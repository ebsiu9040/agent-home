# Shared target list for install.ps1 and check-drift.ps1. ASCII only (PowerShell 5.1).
$RepoRoot   = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$SkillsRoot = Join-Path $RepoRoot 'skills'
$RulesFile  = Join-Path $RepoRoot 'AGENTS.md'
$CodexRulesFile = Join-Path $RepoRoot 'codex\gpt-6.2.md'
$U = $env:USERPROFILE

# Folders where each tool looks for user skills. One junction per skill goes here.
$SkillTargets = @(
  @{ Tool = 'claude';      Dir = Join-Path $U '.claude\skills' },
  @{ Tool = 'codex';       Dir = Join-Path $U '.agents\skills' },
  @{ Tool = 'antigravity'; Dir = Join-Path $U '.gemini\config\skills' }
)

# Global rule files. 'import' writes an @import line; 'copy' writes a byte copy;
# 'concat' writes AGENTS.md followed by the target's Extra file (see Get-ConcatText).
# Codex reads only one global AGENTS.md, so its extra rules must live in the same file.
$RuleTargets = @(
  @{ Tool = 'claude';      Path = Join-Path $U '.claude\CLAUDE.md';         Mode = 'import' },
  @{ Tool = 'codex';       Path = Join-Path $U '.codex\AGENTS.md';          Mode = 'concat'; Extra = $CodexRulesFile },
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

# Text of a 'concat' rule file: each part with LF line endings and no trailing
# newlines, parts joined by one blank line, one final newline. install.ps1 writes
# this text and check-drift.ps1 compares against it, so both must use this function.
function Get-ConcatText([string[]]$Paths) {
  $parts = foreach ($p in $Paths) {
    ([IO.File]::ReadAllText($p, [Text.Encoding]::UTF8) -replace "`r`n", "`n").TrimEnd("`n")
  }
  return ($parts -join "`n`n") + "`n"
}

$Utf8NoBom = New-Object Text.UTF8Encoding($false)

# SHA256 of text as it is written to disk (UTF-8 without BOM), comparable to Get-Sha.
function Get-TextSha([string]$Text) {
  $sha = [Security.Cryptography.SHA256]::Create()
  try { $bytes = $sha.ComputeHash($Utf8NoBom.GetBytes($Text)) } finally { $sha.Dispose() }
  return ([BitConverter]::ToString($bytes) -replace '-', '')
}
