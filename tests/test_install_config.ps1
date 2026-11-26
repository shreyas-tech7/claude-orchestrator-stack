# Tests for the config step of install/install.ps1. Uses a temp CLAUDE_CONFIG_DIR, so your real .claude folder is never touched.
# Run: powershell -ExecutionPolicy Bypass -File tests\test_install_config.ps1

$ErrorActionPreference = 'Stop'
$RepoDir = Split-Path -Parent $PSScriptRoot
$Install = Join-Path (Join-Path $RepoDir 'install') 'install.ps1'
$Shell = (Get-Process -Id $PID).Path
$Work = Join-Path ([System.IO.Path]::GetTempPath()) ('stack-test-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $Work | Out-Null
$script:Pass = 0
$script:Fail = 0
$script:LastOut = ''

function Test-Case([string]$Description, [bool]$Ok) {
  if ($Ok) { $script:Pass++; Write-Host "  ok    $Description" }
  else { $script:Fail++; Write-Host "  FAIL  $Description" }
}

function New-Config([string]$Name) {
  $cfg = Join-Path $Work $Name
  New-Item -ItemType Directory -Path $cfg -Force | Out-Null
  $env:CLAUDE_CONFIG_DIR = $cfg
  return $cfg
}

function Invoke-Installer([string[]]$Extra) {
  $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Install)
  if ($Extra) { $argList += $Extra }
  $previous = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try { $script:LastOut = (& $Shell @argList 2>&1 | Out-String) }
  finally { $ErrorActionPreference = $previous }
  return $LASTEXITCODE
}

function Get-MatchCount([string]$Pattern, [string]$Path) {
  return @((Get-Content -LiteralPath $Path) | Where-Object { $_ -match $Pattern }).Count
}

function Get-ConfigSignature([string]$Cfg) {
  $skip = @('stack-install.log', 'STACK-SETUP-REPORT.md', '.claude-orchestrator-stack')
  $base = (Resolve-Path -LiteralPath $Cfg).Path
  $parts = @()
  foreach ($f in (Get-ChildItem -LiteralPath $base -Recurse -File -Force | Sort-Object FullName)) {
    $rel = $f.FullName.Substring($base.Length)
    if ($rel -match '^[\\/]backups[\\/]') { continue }
    if ($skip -contains $f.Name) { continue }
    $parts += ($rel + '|' + (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash)
  }
  return ($parts -join "`n")
}

$StartRe = '^<!-- *TOOLKIT-ROUTER[: ]*START'

try {
  Write-Host '1. fresh install'
  $cfg = New-Config 'fresh'
  $code = Invoke-Installer @('-Only', 'config')
  Test-Case 'exit code 0' ($code -eq 0)
  Test-Case 'CLAUDE.md has one start marker' ((Get-MatchCount $StartRe (Join-Path $cfg 'CLAUDE.md')) -eq 1)
  $bytes = [System.IO.File]::ReadAllBytes((Join-Path $cfg 'CLAUDE.md'))
  Test-Case 'CLAUDE.md has no byte order mark' (-not ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF))
  Test-Case 'TOOLKIT.md installed' (Test-Path -LiteralPath (Join-Path $cfg 'TOOLKIT.md'))
  Test-Case 'three agents installed' (@(Get-ChildItem -LiteralPath (Join-Path $cfg 'agents') -Filter '*.md').Count -eq 3)
  Test-Case 'prompt-builder skill installed' (Test-Path -LiteralPath (Join-Path $cfg 'skills\prompt-builder\SKILL.md'))
  Test-Case 'version stamp written' (Test-Path -LiteralPath (Join-Path $cfg '.claude-orchestrator-stack'))

  Write-Host '2. second run changes nothing'
  $before = Get-ConfigSignature $cfg
  $code = Invoke-Installer @('-Only', 'config')
  $after = Get-ConfigSignature $cfg
  Test-Case 'files are identical' ($before -ceq $after)
  Test-Case 'router reported as current' ($script:LastOut -match 'router: already current')
  Test-Case 'no backup folder made' (-not (Test-Path -LiteralPath (Join-Path $cfg 'backups')))

  Write-Host "3. existing CLAUDE.md without markers keeps the user's text"
  $cfg = New-Config 'nomarkers'
  [System.IO.File]::WriteAllText((Join-Path $cfg 'CLAUDE.md'), "# My rules`r`n- Always use tabs.`r`n")
  $code = Invoke-Installer @('-Only', 'config')
  $lines = Get-Content -LiteralPath (Join-Path $cfg 'CLAUDE.md')
  Test-Case 'user text still first' ($lines[0] -eq '# My rules')
  Test-Case 'user rule kept' (($lines -join "`n") -match 'Always use tabs')
  Test-Case 'router block appended' (($lines -join "`n") -match 'TOOLKIT-ROUTER:END')
  Test-Case 'backup made' (@(Get-ChildItem -LiteralPath (Join-Path $cfg 'backups') -Recurse -Filter 'CLAUDE.md' -ErrorAction SilentlyContinue).Count -ge 1)

  Write-Host '4. old router block is replaced, text around it is kept'
  $cfg = New-Config 'oldblock'
  [System.IO.File]::WriteAllText((Join-Path $cfg 'CLAUDE.md'), "TOP LINE`n<!-- TOOLKIT-ROUTER START -->`nold router text`n<!-- TOOLKIT-ROUTER END -->`nBOTTOM LINE`n")
  $code = Invoke-Installer @('-Only', 'config')
  $path = Join-Path $cfg 'CLAUDE.md'
  $lines = @(Get-Content -LiteralPath $path)
  Test-Case 'old text removed' ((Get-MatchCount 'old router text' $path) -eq 0)
  Test-Case 'top line kept' ($lines[0] -eq 'TOP LINE')
  Test-Case 'bottom line kept' ($lines[$lines.Count - 1] -eq 'BOTTOM LINE')
  Test-Case 'new block present once' ((Get-MatchCount $StartRe $path) -eq 1)

  Write-Host '5. broken markers leave the file alone'
  $cfg = New-Config 'broken'
  $path = Join-Path $cfg 'CLAUDE.md'
  [System.IO.File]::WriteAllText($path, "keep me`n<!-- TOOLKIT-ROUTER:START -->`nno end marker here`n")
  $hashBefore = (Get-FileHash -LiteralPath $path).Hash
  $code = Invoke-Installer @('-Only', 'config')
  Test-Case 'exit code 1' ($code -eq 1)
  Test-Case 'file unchanged' ((Get-FileHash -LiteralPath $path).Hash -eq $hashBefore)

  Write-Host '6. a changed skill is kept, unless -Force'
  $cfg = New-Config 'force'
  $code = Invoke-Installer @('-Only', 'config')
  $skillFile = Join-Path $cfg 'skills\notes\SKILL.md'
  Add-Content -LiteralPath $skillFile -Value 'my local edit'
  Add-Content -LiteralPath (Join-Path $cfg 'TOOLKIT.md') -Value '- my registry line'
  $code = Invoke-Installer @('-Only', 'config')
  Test-Case 'local skill edit kept' ((Get-MatchCount 'my local edit' $skillFile) -eq 1)
  Test-Case 'TOOLKIT.md.new written' (Test-Path -LiteralPath (Join-Path $cfg 'TOOLKIT.md.new'))
  Test-Case 'local registry line kept' ((Get-MatchCount 'my registry line' (Join-Path $cfg 'TOOLKIT.md')) -eq 1)
  $code = Invoke-Installer @('-Only', 'config', '-Force')
  Test-Case 'skill replaced with -Force' ((Get-MatchCount 'my local edit' $skillFile) -eq 0)
  $backedUp = @(Get-ChildItem -LiteralPath (Join-Path $cfg 'backups') -Recurse -File | Where-Object { (Get-Content -LiteralPath $_.FullName -Raw) -match 'my local edit' })
  Test-Case 'old skill backed up' ($backedUp.Count -ge 1)

  Write-Host '7. dry run changes nothing'
  $cfg = New-Config 'dry'
  $code = Invoke-Installer @('-Only', 'config', '-DryRun')
  Test-Case 'exit code 0' ($code -eq 0)
  $written = @(Get-ChildItem -LiteralPath $cfg -Recurse -Force | Where-Object { $_.Name -notlike '.claude.json*' -and $_.FullName -notmatch '[\\/]backups([\\/]|$)' })
  Test-Case 'no files written' ($written.Count -eq 0)

  Write-Host '8. bad options are rejected'
  $code = Invoke-Installer @('-Profile', 'huge')
  Test-Case 'unknown profile fails' ($code -ne 0)
  $code = Invoke-Installer @('-Only', 'nothing')
  Test-Case 'unknown step exits 2' ($code -eq 2)

  Write-Host '9. PowerShell passes -- through to native commands (needed for claude mcp add)'
  $echo = Join-Path $Work 'echoargs.cmd'
  [System.IO.File]::WriteAllText($echo, "@echo %*`r`n")
  $splat = @('mcp', 'add', 'x', '--scope', 'user', '--', 'cmd', '/c', 'npx', '-y', 'pkg')
  $echoed = (& $echo @splat | Out-String).Trim()
  Test-Case "splatted args arrive intact ($echoed)" ($echoed -eq 'mcp add x --scope user -- cmd /c npx -y pkg')
} finally {
  Remove-Item -LiteralPath $Work -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ''
Write-Host "$($script:Pass) passed, $($script:Fail) failed"
if ($script:Fail -gt 0) { exit 1 }
exit 0
