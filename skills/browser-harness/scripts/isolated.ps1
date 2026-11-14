param([Parameter(Mandatory = $true)][string]$Code)
$ErrorActionPreference = 'Stop'
$profileDir = Join-Path $env:USERPROFILE '.codex\browser-harness-isolated\profile'
$chromeExe = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
$portFile = Join-Path $profileDir 'DevToolsActivePort'
New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
$browser = Get-CimInstance Win32_Process -Filter "Name = 'chrome.exe'" | Where-Object {
    $_.CommandLine -like "*--user-data-dir=$profileDir*" -and $_.CommandLine -notmatch '--type='
} | Select-Object -First 1
if (-not $browser) {
    Start-Process -FilePath $chromeExe -ArgumentList @('--headless=new', '--remote-debugging-address=127.0.0.1', '--remote-debugging-port=0', "--user-data-dir=$profileDir", '--no-first-run', 'about:blank') -WindowStyle Hidden
    for ($i = 0; $i -lt 50 -and -not (Test-Path -LiteralPath $portFile); $i++) { Start-Sleep -Milliseconds 200 }
    $browser = Get-CimInstance Win32_Process -Filter "Name = 'chrome.exe'" | Where-Object {
        $_.CommandLine -like "*--user-data-dir=$profileDir*" -and $_.CommandLine -notmatch '--type='
    } | Select-Object -First 1
}
if (-not $browser -or -not (Test-Path -LiteralPath $portFile)) { throw 'Isolated Chrome did not start.' }
$port = (Get-Content -LiteralPath $portFile -TotalCount 1)
if ($port -notmatch '^\d+$' -or [int]$port -lt 1024 -or [int]$port -gt 65535) { throw 'Invalid isolated Chrome port.' }
$listener = Get-NetTCPConnection -LocalPort ([int]$port) -State Listen -ErrorAction SilentlyContinue | Where-Object { $_.LocalAddress -eq '127.0.0.1' -and $_.OwningProcess -eq $browser.ProcessId }
if (-not $listener) { throw 'Isolated Chrome listener could not be verified; refusing to connect.' }
$env:BU_NAME = "isolated-$port"
$env:BU_CDP_URL = "http://127.0.0.1:$port"
$env:BH_TAB_MARKER = '0'
$env:BH_RECORD = '0'
$Code | & browser-harness
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
