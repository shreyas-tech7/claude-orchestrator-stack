<#
.SYNOPSIS
  Checks that claude-orchestrator-stack is installed. Changes nothing.

.DESCRIPTION
  Exit code 0 when every required item is present, 1 otherwise.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\install\verify.ps1 -Profile full
#>
[CmdletBinding()]
param(
  [Alias('Profile')]
  [ValidateSet('core', 'full')]
  [string]$StackProfile = 'core'
)

$RepoDir = Split-Path -Parent $PSScriptRoot
if ($env:CLAUDE_CONFIG_DIR) { $ClaudeDir = $env:CLAUDE_CONFIG_DIR } else { $ClaudeDir = Join-Path $HOME '.claude' }
$script:Missing = 0

function Get-App([string]$Name) {
  $found = Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($found) { return $found.Path }
  return $null
}

function Get-NativeOutput([string]$Exe, [string[]]$Arguments) {
  if (-not $Exe) { return '' }
  $previous = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try { return ((& $Exe @Arguments 2>$null) | Out-String) }
  catch { return '' }
  finally { $ErrorActionPreference = $previous }
}

function Write-Line([string]$State, [string]$Label) { Write-Host ('  {0,-8} {1}' -f $State, $Label) }

function Test-Need([string]$Label, [bool]$Ok) {
  if ($Ok) { Write-Line 'OK' $Label } else { Write-Line 'MISSING' $Label; $script:Missing++ }
}

function Test-Want([string]$Label, [bool]$Ok) {
  if ($Ok) { Write-Line 'OK' $Label } else { Write-Line 'INFO' "$Label (not installed)" }
}

function Test-FullNeed([string]$Label, [bool]$Ok) {
  if ($StackProfile -eq 'full') { Test-Need $Label $Ok } else { Test-Want $Label $Ok }
}

function Test-SkillFile([string]$Name) {
  return (Test-Path -LiteralPath (Join-Path (Join-Path (Join-Path $ClaudeDir 'skills') $Name) 'SKILL.md'))
}

Write-Host "claude-orchestrator-stack verify (profile: $StackProfile, config folder: $ClaudeDir)"

Write-Host 'Config'
$claudeMd = Join-Path $ClaudeDir 'CLAUDE.md'
$routerOk = $false
if (Test-Path -LiteralPath $claudeMd) {
  $text = [System.IO.File]::ReadAllText($claudeMd)
  $routerOk = ($text -match '(?m)^<!-- *TOOLKIT-ROUTER[: ]*START') -and ($text -match '(?m)^<!-- *TOOLKIT-ROUTER[: ]*END')
}
Test-Need 'router block in CLAUDE.md' $routerOk
Test-Need 'TOOLKIT.md' (Test-Path -LiteralPath (Join-Path $ClaudeDir 'TOOLKIT.md'))
foreach ($agent in (Get-ChildItem -LiteralPath (Join-Path (Join-Path $RepoDir 'global') 'agents') -Filter '*.md' -File | Sort-Object Name)) {
  Test-Need ("agent " + $agent.BaseName) (Test-Path -LiteralPath (Join-Path (Join-Path $ClaudeDir 'agents') $agent.Name))
}
foreach ($skill in (Get-ChildItem -LiteralPath (Join-Path (Join-Path $RepoDir 'global') 'skills') -Directory | Sort-Object Name)) {
  Test-Need ("skill " + $skill.Name) (Test-SkillFile $skill.Name)
}

Write-Host 'Plugins'
$claude = Get-App 'claude'
if ($claude) {
  $ids = @()
  try {
    $json = Get-NativeOutput $claude @('plugin', 'list', '--json')
    if ($json.Trim()) { $ids = @(($json | ConvertFrom-Json) | ForEach-Object { $_.id }) }
  } catch { $ids = @() }
  foreach ($name in @('superpowers', 'ponytail', 'caveman')) {
    $hit = $false
    foreach ($id in $ids) { if ($id -like ($name + '@*')) { $hit = $true } }
    Test-Need $name $hit
  }
} else {
  Write-Line 'MISSING' 'Claude Code (claude) is not on PATH'
  $script:Missing++
}

Write-Host 'Skills from other repos'
Test-Need 'find-skills' (Test-SkillFile 'find-skills')
Test-Need 'security-audit' (Test-SkillFile 'security-audit')
Test-FullNeed 'anatomy' (Test-SkillFile 'anatomy')
Test-FullNeed 'humanizer' (Test-SkillFile 'humanizer')

Write-Host 'Command-line tools'
Test-Need 'graphify' ([bool](Get-App 'graphify'))
foreach ($tool in @('rtk', 'omniroute', 'semgrep', 'skill-scanner', 'mcp-scanner')) { Test-FullNeed $tool ([bool](Get-App $tool)) }
foreach ($tool in @('gitleaks', 'osv-scanner')) { Test-Want $tool ([bool](Get-App $tool)) }

Write-Host 'MCP servers'
if ($claude) {
  $mcpList = Get-NativeOutput $claude @('mcp', 'list')
  Test-Need 'chrome-devtools' ($mcpList -match 'chrome-devtools')
  Test-FullNeed 'playwright' ($mcpList -match 'playwright')
}

if ($script:Missing -eq 0) {
  Write-Host 'All required items are present.'
  exit 0
}
Write-Host "$($script:Missing) required item(s) missing. Run install\install.ps1 -Profile $StackProfile, then check again."
exit 1
