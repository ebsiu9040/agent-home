# Check that every tool reads the current agent-home version. ASCII only (PowerShell 5.1).
# Exit code 0 = no drift. Exit code 1 = drift found (each problem is printed).
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'targets.ps1')
$problems = New-Object System.Collections.Generic.List[string]

foreach ($t in $SkillTargets) {
  foreach ($name in $SkillNames) {
    $src = Join-Path $SkillsRoot $name
    $dst = Join-Path $t.Dir $name
    $target = Get-JunctionTarget $dst
    if (-not (Test-Path -LiteralPath $dst)) { $problems.Add("missing  $($t.Tool): $dst") }
    elseif (-not $target) { $problems.Add("not-link $($t.Tool): $dst is a real folder") }
    elseif ((Resolve-Path -LiteralPath $target).Path -ne $src) { $problems.Add("wrong    $($t.Tool): $dst -> $target") }
    elseif ((Get-Sha (Join-Path $dst 'SKILL.md')) -ne (Get-Sha (Join-Path $src 'SKILL.md'))) { $problems.Add("hash     $($t.Tool): $dst") }
  }
}

foreach ($t in $SkillTargets) {
  foreach ($stale in (Get-StaleLinks $t.Dir)) { $problems.Add("stale    $($t.Tool): $stale points to a deleted skill") }
}

foreach ($dir in $LegacyDirs) {
  foreach ($name in $SkillNames) {
    $old = Join-Path $dir $name
    if (Test-Path -LiteralPath $old) { $problems.Add("legacy   duplicate $old") }
  }
}
foreach ($name in $SkillNames) {
  $old = Join-Path $LegacyCommandDir "$name.md"
  if (Test-Path -LiteralPath $old) { $problems.Add("legacy   duplicate $old") }
}

foreach ($r in $RuleTargets) {
  if (-not (Test-Path -LiteralPath $r.Path)) { $problems.Add("missing  rules $($r.Tool): $($r.Path)"); continue }
  if ($r.Mode -eq 'import') {
    if ([IO.File]::ReadAllText($r.Path) -ne ($ClaudeImportLine + "`n")) { $problems.Add("rules    $($r.Tool): $($r.Path) is not the import line") }
  } elseif ($r.Mode -eq 'concat') {
    if ((Get-Sha $r.Path) -ne (Get-TextSha (Get-ConcatText @($RulesFile, $r.Extra)))) {
      $problems.Add("rules    $($r.Tool): $($r.Path) differs from AGENTS.md + $(Split-Path $r.Extra -Leaf)")
    }
  } elseif ((Get-Sha $r.Path) -ne (Get-Sha $RulesFile)) {
    $problems.Add("rules    $($r.Tool): $($r.Path) differs from AGENTS.md")
  }
}

$checked = $SkillTargets.Count * $SkillNames.Count + $RuleTargets.Count
if ($problems.Count -eq 0) { Write-Host "drift: OK ($checked links and rule files checked)"; exit 0 }
$problems | ForEach-Object { Write-Host $_ }
Write-Host "drift: $($problems.Count) problem(s)"
exit 1
