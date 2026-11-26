<#
.SYNOPSIS
  claude-orchestrator-stack installer for Windows (Windows PowerShell 5.1 or PowerShell 7).

.DESCRIPTION
  Safe to run more than once. Run with -DryRun first to see the plan.
  On macOS, Linux and WSL, use install/install.sh instead.

.PARAMETER StackProfile
  core (default) or full. Alias: -Profile. full adds rtk, OmniRoute, anatomy,
  humanizer, the playwright MCP server and the security scanners.

.PARAMETER Only
  Run only these steps: config, plugins, skills, clis, mcp, app-skills.
  Example: -Only config,mcp

.PARAMETER DryRun
  Print what would happen. Change nothing.

.PARAMETER Force
  Replace your copies of this stack's skills, agents and TOOLKIT.md.
  Old copies go to the backups folder first.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\install\install.ps1 -DryRun

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\install\install.ps1 -Profile full
#>
[CmdletBinding()]
param(
  [Alias('Profile')]
  [ValidateSet('core', 'full')]
  [string]$StackProfile = 'core',
  [string[]]$Only = @(),
  [switch]$DryRun,
  [switch]$Force
)

$ErrorActionPreference = 'Stop'

if ($PSVersionTable.PSEdition -eq 'Core' -and -not $IsWindows) {
  Write-Host 'This is not Windows. Use install/install.sh instead.'
  exit 1
}

$StackVersion = '1.0.0'
$RepoDir = Split-Path -Parent $PSScriptRoot
if ($env:CLAUDE_CONFIG_DIR) { $ClaudeDir = $env:CLAUDE_CONFIG_DIR } else { $ClaudeDir = Join-Path $HOME '.claude' }
$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$BackupDir = Join-Path (Join-Path $ClaudeDir 'backups') ('stack-' + $Stamp)
$LogFile = Join-Path $ClaudeDir 'stack-install.log'
$ReportFile = Join-Path $ClaudeDir 'STACK-SETUP-REPORT.md'
$AppSkillsDir = Join-Path (Join-Path $RepoDir 'dist') 'app-skills'
$AppSkills = @('prompt-builder', 'ambition', 'vibe-security-check', 'cinematic-site-builder', 'autoresearch-loop', 'fable-playbook', 'meeting-notes', 'content-repurposer', 'invoice-extractor')
$ValidSteps = @('config', 'plugins', 'skills', 'clis', 'mcp', 'app-skills')
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

$script:Results = New-Object System.Collections.ArrayList
$script:Manual = New-Object System.Collections.ArrayList
$script:Failed = 0
$script:OsName = 'Windows'

# Accept both -Only config,mcp and -Only "config,mcp" (the second form is what -File passes).
$script:OnlySteps = @()
foreach ($entry in $Only) {
  foreach ($piece in ($entry -split ',')) {
    $name = $piece.Trim()
    if ($name) { $script:OnlySteps += $name }
  }
}
foreach ($stepName in $script:OnlySteps) {
  if ($ValidSteps -notcontains $stepName) {
    Write-Host "Unknown step in -Only: $stepName (use $($ValidSteps -join ', '))"
    exit 2
  }
}

# ---------- helpers ----------
function Write-Section([string]$Title) { Write-Host ''; Write-Host "== $Title" }

function Add-Result([string]$Status, [string]$Item, [string]$Detail) {
  if ($DryRun -and $Status -eq 'ok') { $Status = 'plan' }
  [void]$script:Results.Add([pscustomobject]@{ Status = $Status; Item = $Item; Detail = $Detail })
  if ($Status -eq 'failed') { $script:Failed++ }
  Write-Host ('  {0,-8} {1}: {2}' -f $Status, $Item, $Detail)
}

function Add-Manual([string]$Text) { [void]$script:Manual.Add($Text) }

function Test-Step([string]$Name) {
  if ($script:OnlySteps.Count -eq 0) { return $true }
  return ($script:OnlySteps -contains $Name)
}

function Test-Full { return ($StackProfile -eq 'full') }

function Get-App([string]$Name) {
  # Applications only (.exe, .cmd, .bat). This skips .ps1 shims that an execution policy may block.
  $found = Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($found) { return $found.Path }
  return $null
}

function Get-NativeOutput([string]$Exe, [string[]]$Arguments) {
  # Windows PowerShell 5.1 can turn native stderr into a terminating error when the preference is Stop.
  if (-not $Exe) { return '' }
  $previous = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try { return ((& $Exe @Arguments 2>$null) | Out-String).Trim() }
  catch { return '' }
  finally { $ErrorActionPreference = $previous }
}

function Write-Utf8([string]$Path, [string]$Text) {
  [System.IO.File]::WriteAllText($Path, $Text, $Utf8NoBom)
}

function Add-Log([string]$Text) {
  if ($DryRun) { return }
  [System.IO.File]::AppendAllText($LogFile, $Text + [Environment]::NewLine, $Utf8NoBom)
}

function Invoke-Logged([string]$Exe, [string[]]$Arguments) {
  $label = '(missing command)'
  if ($Exe) { $label = [System.IO.Path]::GetFileNameWithoutExtension($Exe) }
  $display = ($label + ' ' + ($Arguments -join ' ')).Trim()
  if ($DryRun) {
    Write-Host "  [dry-run] $display"
    return $true
  }
  Add-Log ('$ ' + $display)
  $previous = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  $code = 1
  $output = ''
  try {
    $output = $null | & $Exe @Arguments 2>&1 | Out-String
    $code = $LASTEXITCODE
  } catch {
    $output = ($_ | Out-String)
    $code = 1
  } finally {
    $ErrorActionPreference = $previous
  }
  Add-Log $output
  return ($code -eq 0)
}

function Backup-Item([string]$Path) {
  if ($DryRun) { return }
  if (-not (Test-Path -LiteralPath $Path)) { return }
  $full = (Resolve-Path -LiteralPath $Path).Path
  $root = (Resolve-Path -LiteralPath $ClaudeDir).Path
  $relative = $full.Substring($root.Length).TrimStart([char[]]@('\', '/'))
  $dest = Join-Path $BackupDir $relative
  $parent = Split-Path -Parent $dest
  if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
  Copy-Item -LiteralPath $full -Destination $dest -Recurse -Force
}

function Get-TreeSignature([string]$Path) {
  if (Test-Path -LiteralPath $Path -PathType Leaf) {
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
  }
  $base = (Resolve-Path -LiteralPath $Path).Path
  $parts = @()
  foreach ($file in (Get-ChildItem -LiteralPath $base -Recurse -File -Force | Sort-Object FullName)) {
    $relative = $file.FullName.Substring($base.Length).TrimStart([char[]]@('\', '/')) -replace '\\', '/'
    $parts += ($relative + '|' + (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash)
  }
  return ($parts -join "`n")
}

function Test-NodeForOmniRoute {
  # OmniRoute needs Node 22.22 or newer in the 22 line, or Node 24 or newer.
  $node = Get-App 'node'
  if (-not $node) { return $false }
  $version = (Get-NativeOutput $node @('-v')).TrimStart('v')
  $bits = $version.Split('.')
  $major = 0
  $minor = 0
  if (-not [int]::TryParse($bits[0], [ref]$major)) { return $false }
  if ($bits.Count -gt 1) { [void][int]::TryParse($bits[1], [ref]$minor) }
  if ($major -ge 24) { return $true }
  if ($major -eq 22 -and $minor -ge 22) { return $true }
  return $false
}

# ---------- preflight ----------
function Invoke-Preflight {
  Write-Section 'Preflight'
  Write-Host "  OS: $($script:OsName) | profile: $StackProfile | stack: $StackVersion | config folder: $ClaudeDir"
  if ($DryRun) { Write-Host '  Dry run: nothing will change.' }

  if (-not (Get-App 'git')) {
    Write-Host '  git is required. Install Git for Windows (winget install Git.Git), then run this again.'
    exit 1
  }
  $claude = Get-App 'claude'
  if ($claude) {
    Add-Result 'found' 'claude' (Get-NativeOutput $claude @('--version'))
  } else {
    Add-Result 'missing' 'claude' 'plugins and MCP servers will be skipped'
    Add-Manual 'Install Claude Code: irm https://claude.ai/install.ps1 | iex (or npm install -g @anthropic-ai/claude-code with Node 22+). Sign in by running claude once. Then run this installer again.'
  }
  $node = Get-App 'node'
  if ($node) { Add-Result 'found' 'node' (Get-NativeOutput $node @('-v')) }
  else {
    Add-Result 'missing' 'node' 'skills CLI, MCP servers and OmniRoute need it'
    Add-Manual 'Install Node.js 22 LTS or newer: winget install OpenJS.NodeJS.LTS. Then run this installer again.'
  }
  $uv = Get-App 'uv'
  if ($uv) { Add-Result 'found' 'uv' (Get-NativeOutput $uv @('--version')) }
  else {
    Add-Result 'missing' 'uv' 'Graphify and the scanners need it'
    Add-Manual 'Install uv: powershell -ExecutionPolicy Bypass -c "irm https://astral.sh/uv/install.ps1 | iex". Then run this installer again.'
  }
  if (-not $DryRun) {
    if (-not (Test-Path -LiteralPath $ClaudeDir)) { New-Item -ItemType Directory -Path $ClaudeDir -Force | Out-Null }
    Write-Utf8 $LogFile ''
  }
}

# ---------- step: config ----------
function Merge-Router {
  $target = Join-Path $ClaudeDir 'CLAUDE.md'
  $blockPath = Join-Path (Join-Path $RepoDir 'global') 'CLAUDE.md'
  $block = [System.IO.File]::ReadAllText($blockPath)
  $startRe = '^<!-- *TOOLKIT-ROUTER[: ]*START'
  $endRe = '^<!-- *TOOLKIT-ROUTER[: ]*END'
  $blockLines = $block.TrimEnd([char[]]@("`r", "`n")) -split "`r?`n"

  if (-not (Test-Path -LiteralPath $target)) {
    if (-not $DryRun) { Write-Utf8 $target (($blockLines -join "`n") + "`n") }
    Add-Result 'ok' 'router' "created $target"
    return
  }

  $text = [System.IO.File]::ReadAllText($target)
  if ($text.Contains("`r`n")) { $nl = "`r`n" } else { $nl = "`n" }
  $lines = $text -split "`r?`n"
  $starts = @($lines | Where-Object { $_ -match $startRe }).Count
  $ends = @($lines | Where-Object { $_ -match $endRe }).Count

  if ($starts -eq 0 -and $ends -eq 0) {
    $kept = $text.TrimEnd([char[]]@("`r", "`n"))
    if ($kept.Length -gt 0) { $joined = $kept + $nl + $nl + ($blockLines -join $nl) + $nl }
    else { $joined = ($blockLines -join $nl) + $nl }
    if (-not $DryRun) { Backup-Item $target; Write-Utf8 $target $joined }
    Add-Result 'ok' 'router' 'appended the router block to your CLAUDE.md (backup kept)'
    return
  }
  if ($starts -ne 1 -or $ends -ne 1) {
    Add-Result 'failed' 'router' "found $starts start and $ends end markers in $target. Fix them by hand, then run again"
    return
  }
  $startIndex = -1
  $endIndex = -1
  for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -match $startRe) { $startIndex = $i }
    if ($lines[$i] -match $endRe) { $endIndex = $i }
  }
  if ($startIndex -ge $endIndex) {
    Add-Result 'failed' 'router' "the END marker comes before the START marker in $target. Fix it by hand"
    return
  }
  $out = New-Object System.Collections.Generic.List[string]
  for ($i = 0; $i -lt $startIndex; $i++) { $out.Add($lines[$i]) }
  foreach ($line in $blockLines) { $out.Add($line) }
  for ($i = $endIndex + 1; $i -lt $lines.Count; $i++) { $out.Add($lines[$i]) }
  $merged = ($out -join $nl)
  if ($merged -ceq $text) {
    Add-Result 'skip' 'router' 'already current'
    return
  }
  if (-not $DryRun) { Backup-Item $target; Write-Utf8 $target $merged }
  Add-Result 'ok' 'router' 'replaced the block between the markers (backup kept)'
}

function Install-Item([string]$Kind, [string]$Source, [string]$Dest) {
  $name = Split-Path -Leaf $Dest
  if (-not (Test-Path -LiteralPath $Dest)) {
    if (-not $DryRun) { Copy-Item -LiteralPath $Source -Destination $Dest -Recurse -Force }
    Add-Result 'ok' "$Kind $name" 'installed'
    return
  }
  if ((Get-TreeSignature $Source) -ceq (Get-TreeSignature $Dest)) {
    Add-Result 'skip' "$Kind $name" 'already current'
    return
  }
  if ($Force) {
    if (-not $DryRun) {
      Backup-Item $Dest
      Remove-Item -LiteralPath $Dest -Recurse -Force
      Copy-Item -LiteralPath $Source -Destination $Dest -Recurse -Force
    }
    Add-Result 'ok' "$Kind $name" 'replaced (backup kept)'
  } else {
    Add-Result 'skip' "$Kind $name" 'yours differs, kept it (use -Force to replace)'
  }
}

function Invoke-ConfigStep {
  Write-Section 'Config: router, registry, skills, agents'
  $agentsDir = Join-Path $ClaudeDir 'agents'
  $skillsDir = Join-Path $ClaudeDir 'skills'
  if (-not $DryRun) {
    foreach ($dir in @($agentsDir, $skillsDir)) {
      if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    }
  }
  Merge-Router

  $toolkitSource = Join-Path (Join-Path $RepoDir 'global') 'TOOLKIT.md'
  $toolkit = Join-Path $ClaudeDir 'TOOLKIT.md'
  if (-not (Test-Path -LiteralPath $toolkit)) {
    if (-not $DryRun) { Copy-Item -LiteralPath $toolkitSource -Destination $toolkit -Force }
    Add-Result 'ok' 'TOOLKIT.md' 'installed'
  } elseif ((Get-TreeSignature $toolkitSource) -ceq (Get-TreeSignature $toolkit)) {
    Add-Result 'skip' 'TOOLKIT.md' 'already current'
  } elseif ($Force) {
    if (-not $DryRun) { Backup-Item $toolkit; Copy-Item -LiteralPath $toolkitSource -Destination $toolkit -Force }
    Add-Result 'ok' 'TOOLKIT.md' 'replaced (backup kept)'
  } else {
    if (-not $DryRun) { Copy-Item -LiteralPath $toolkitSource -Destination ($toolkit + '.new') -Force }
    Add-Result 'skip' 'TOOLKIT.md' 'yours has local changes, wrote TOOLKIT.md.new to compare'
  }

  foreach ($agent in (Get-ChildItem -LiteralPath (Join-Path (Join-Path $RepoDir 'global') 'agents') -Filter '*.md' -File | Sort-Object Name)) {
    Install-Item 'agent' $agent.FullName (Join-Path $agentsDir $agent.Name)
  }
  foreach ($skill in (Get-ChildItem -LiteralPath (Join-Path (Join-Path $RepoDir 'global') 'skills') -Directory | Sort-Object Name)) {
    Install-Item 'skill' $skill.FullName (Join-Path $skillsDir $skill.Name)
  }
  if (-not $DryRun) {
    Write-Utf8 (Join-Path $ClaudeDir '.claude-orchestrator-stack') ("claude-orchestrator-stack $StackVersion installed $Stamp from $RepoDir`n")
  }
}

# ---------- step: plugins ----------
function Get-PluginIds {
  $claude = Get-App 'claude'
  if (-not $claude) { return @() }
  $previous = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    $json = (& $claude plugin list --json 2>$null | Out-String)
    if (-not $json.Trim()) { return @() }
    $items = $json | ConvertFrom-Json
    return @($items | ForEach-Object { $_.id })
  } catch {
    return @()
  } finally {
    $ErrorActionPreference = $previous
  }
}

function Test-Plugin([string]$Name) {
  $ids = @(Get-PluginIds)
  foreach ($id in $ids) { if ($id -like ($Name + '@*')) { return $true } }
  return $false
}

function Install-Plugin([string]$Name, [string]$Spec, [string]$Marketplace) {
  $claude = Get-App 'claude'
  if (Test-Plugin $Name) { Add-Result 'skip' "plugin $Name" 'already installed'; return }
  if ($Marketplace) {
    if (-not (Invoke-Logged $claude @('plugin', 'marketplace', 'add', $Marketplace))) {
      Add-Result 'failed' "plugin $Name" "could not add marketplace $Marketplace (see $LogFile)"
      return
    }
  }
  if (Invoke-Logged $claude @('plugin', 'install', $Spec, '-y')) { Add-Result 'ok' "plugin $Name" $Spec }
  else { Add-Result 'failed' "plugin $Name" "install failed (see $LogFile)" }
}

function Install-Superpowers {
  $claude = Get-App 'claude'
  if (Test-Plugin 'superpowers') { Add-Result 'skip' 'plugin superpowers' 'already installed'; return }
  if ($DryRun) {
    Write-Host '  [dry-run] claude plugin install superpowers@anthropic-plugin-directory -y'
    Write-Host '  [dry-run]   fallback: superpowers@claude-plugins-official, then obra/superpowers-marketplace'
    Add-Result 'ok' 'plugin superpowers' 'would install'
    return
  }
  foreach ($spec in @('superpowers@anthropic-plugin-directory', 'superpowers@claude-plugins-official')) {
    if (Invoke-Logged $claude @('plugin', 'install', $spec, '-y')) { Add-Result 'ok' 'plugin superpowers' $spec; return }
  }
  if ((Invoke-Logged $claude @('plugin', 'marketplace', 'add', 'obra/superpowers-marketplace')) -and
      (Invoke-Logged $claude @('plugin', 'install', 'superpowers@superpowers-marketplace', '-y'))) {
    Add-Result 'ok' 'plugin superpowers' 'superpowers@superpowers-marketplace'
    return
  }
  Add-Result 'failed' 'plugin superpowers' "all three sources failed (see $LogFile)"
}

function Invoke-PluginsStep {
  Write-Section 'Plugins'
  if (-not (Get-App 'claude')) { Add-Result 'skip' 'plugins' 'Claude Code is not installed'; return }
  Install-Superpowers
  Install-Plugin 'ponytail' 'ponytail@ponytail' 'DietrichGebert/ponytail'
  Install-Plugin 'caveman' 'caveman@caveman' 'JuliusBrussee/caveman'
}

# ---------- step: skills from other repos ----------
function Install-SkillCli([string]$Name, [string]$Source, [string]$Skill) {
  $npx = Get-App 'npx'
  $dest = Join-Path (Join-Path $ClaudeDir 'skills') $Name
  if ((Test-Path -LiteralPath $dest) -and -not $Force) { Add-Result 'skip' "skill $Name" 'already installed'; return }
  $cliArgs = @('-y', 'skills', 'add', $Source)
  if ($Skill) { $cliArgs += @('--skill', $Skill) }
  $cliArgs += @('-g', '-a', 'claude-code', '-y')
  if (Invoke-Logged $npx $cliArgs) { Add-Result 'ok' "skill $Name" "from $Source" }
  else { Add-Result 'failed' "skill $Name" "skills CLI failed (see $LogFile)" }
}

function Invoke-SkillsStep {
  Write-Section 'Skills from other repos'
  if (-not (Get-App 'npx')) { Add-Result 'skip' 'skills' 'npx (Node.js) is not installed'; return }
  Install-SkillCli 'find-skills' 'vercel-labs/skills' 'find-skills'
  Install-SkillCli 'security-audit' 'https://github.com/cloudflare/security-audit-skill' 'security-audit'
  if (Test-Full) {
    Install-SkillCli 'anatomy' 'wheresryan22/anatomy' ''
    Install-SkillCli 'humanizer' 'blader/humanizer' ''
  }
}

# ---------- step: command-line tools ----------
function Get-UvToolPath([string]$Command) {
  $found = Get-App $Command
  if ($found) { return $found }
  $uv = Get-App 'uv'
  if (-not $uv) { return $null }
  $binDir = Get-NativeOutput $uv @('tool', 'dir', '--bin')
  if (-not $binDir) { return $null }
  foreach ($ext in @('.exe', '.cmd', '')) {
    $candidate = Join-Path $binDir ($Command + $ext)
    if (Test-Path -LiteralPath $candidate) { return $candidate }
  }
  return $null
}

function Install-UvTool([string]$Command, [string]$Package, [string[]]$Extra) {
  if (Get-App $Command) { Add-Result 'skip' $Command 'already installed'; return }
  $uv = Get-App 'uv'
  if (-not $uv) { Add-Result 'skip' $Command 'uv is not installed'; return }
  $uvArgs = @('tool', 'install')
  if ($Extra) { $uvArgs += $Extra }
  $uvArgs += $Package
  if (Invoke-Logged $uv $uvArgs) { Add-Result 'ok' $Command "uv tool install $Package" }
  else { Add-Result 'failed' $Command "uv tool install $Package failed (see $LogFile)" }
}

function Invoke-ClisStep {
  Write-Section 'Command-line tools'
  $uv = Get-App 'uv'
  if (Get-App 'graphify') {
    Add-Result 'skip' 'graphify' 'already installed'
  } elseif ($uv) {
    if (Invoke-Logged $uv @('tool', 'install', 'graphifyy')) {
      $graphify = 'graphify'
      if (-not $DryRun) { $graphify = Get-UvToolPath 'graphify' }
      if ($graphify -and (Invoke-Logged $graphify @('install'))) { Add-Result 'ok' 'graphify' 'installed and registered with Claude Code' }
      else { Add-Result 'failed' 'graphify' "installed, but 'graphify install' failed (see $LogFile)" }
      if (-not $DryRun -and -not (Get-App 'graphify')) {
        Add-Manual "Add uv's tool folder to PATH so 'graphify' runs: uv tool update-shell, then open a new terminal."
      }
    } else {
      Add-Result 'failed' 'graphify' "uv tool install graphifyy failed (see $LogFile)"
    }
  } else {
    Add-Result 'skip' 'graphify' 'uv is not installed'
    Add-Manual 'Install Graphify after uv: uv tool install graphifyy, then graphify install.'
  }

  if (-not (Test-Full)) { return }

  # rtk. winget asks you to accept its terms on first use, so a failure here becomes a manual step.
  if (Get-App 'rtk') {
    Add-Result 'skip' 'rtk' "already installed (check that 'rtk gain' works)"
  } else {
    $winget = Get-App 'winget'
    if (-not $winget) {
      Add-Result 'skip' 'rtk' 'winget not found'
      Add-Manual 'Install rtk from https://github.com/rtk-ai/rtk (Windows section of its install guide), then run: rtk init -g'
    } elseif (Invoke-Logged $winget @('install', '--id', 'rtk-ai.rtk', '-e')) {
      $rtk = Get-App 'rtk'
      if ($DryRun) { $rtk = 'rtk' }
      if (-not $rtk) {
        Add-Result 'partial' 'rtk' 'installed, but not on PATH yet'
        Add-Manual 'Open a new terminal, then run: rtk init -g'
      } elseif (Invoke-Logged $rtk @('init', '-g')) {
        Add-Result 'ok' 'rtk' 'installed and hooked into Claude Code'
      } else {
        Add-Result 'partial' 'rtk' "installed, but 'rtk init -g' failed"
        Add-Manual 'Run: rtk init -g'
      }
    } else {
      Add-Result 'skip' 'rtk' 'winget install did not finish'
      Add-Manual 'Install rtk: winget install rtk-ai.rtk (accept the winget terms when it asks), then run: rtk init -g'
    }
  }

  # OmniRoute
  $npm = Get-App 'npm'
  if (Get-App 'omniroute') {
    Add-Result 'skip' 'omniroute' 'already installed'
  } elseif (-not $npm) {
    Add-Result 'skip' 'omniroute' 'npm is not installed'
  } elseif (-not (Test-NodeForOmniRoute)) {
    Add-Result 'skip' 'omniroute' 'needs Node 22.22+ or 24+'
    Add-Manual 'Upgrade Node.js, then run: npm install -g omniroute'
  } elseif (Invoke-Logged $npm @('install', '-g', 'omniroute')) {
    Add-Result 'ok' 'omniroute' 'installed. Start it with: omniroute'
  } else {
    Add-Result 'failed' 'omniroute' "npm install -g omniroute failed (see $LogFile)"
  }
  Add-Manual "Start OmniRoute (omniroute), open http://localhost:20128 and connect free-tier providers with their own API keys. Never run 'omniroute configure claude'."

  # Scanners
  Install-UvTool 'semgrep' 'semgrep' @()
  Install-UvTool 'skill-scanner' 'cisco-ai-skill-scanner' @()
  Install-UvTool 'mcp-scanner' 'cisco-ai-mcp-scanner' @('--python', '3.13')
  foreach ($tool in @('gitleaks', 'osv-scanner')) {
    if (Get-App $tool) { Add-Result 'skip' $tool 'already installed' }
    else {
      Add-Result 'skip' $tool 'install it by hand on Windows'
      Add-Manual "Install $tool from its GitHub releases page (see TOOLKIT.md, Security scanners)."
    }
  }
}

# ---------- step: MCP servers ----------
function Add-Mcp([string]$Name, [string]$Package) {
  $claude = Get-App 'claude'
  $display = "claude mcp add $Name --scope user -- cmd /c npx -y $Package"
  if ($DryRun) {
    Write-Host "  [dry-run] $display"
    Add-Result 'ok' "mcp $Name" 'would add'
    return
  }
  $previous = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  $code = 1
  $out = ''
  try {
    $mcpArgs = @('mcp', 'add', $Name, '--scope', 'user', '--', 'cmd', '/c', 'npx', '-y', $Package)
    $out = $null | & $claude @mcpArgs 2>&1 | Out-String
    $code = $LASTEXITCODE
  } catch {
    $out = ($_ | Out-String)
    $code = 1
  } finally {
    $ErrorActionPreference = $previous
  }
  Add-Log ('$ ' + $display)
  Add-Log $out
  if ($code -eq 0) { Add-Result 'ok' "mcp $Name" 'added for all projects' }
  elseif ($out -match 'already exists') { Add-Result 'skip' "mcp $Name" 'already configured' }
  else { Add-Result 'failed' "mcp $Name" "claude mcp add failed (see $LogFile)" }
}

function Invoke-McpStep {
  Write-Section 'MCP servers'
  if (-not (Get-App 'claude')) { Add-Result 'skip' 'mcp' 'Claude Code is not installed'; return }
  Add-Mcp 'chrome-devtools' 'chrome-devtools-mcp@latest'
  if (Test-Full) { Add-Mcp 'playwright' '@playwright/mcp@latest' }
}

# ---------- step: zip skills for the Claude app ----------
function Invoke-AppSkillsStep {
  Write-Section 'Skills for the Claude app (chat)'
  if ($DryRun) {
    Write-Host "  [dry-run] zip $($AppSkills -join ' ') into $AppSkillsDir"
    Add-Result 'ok' 'app skills' 'would package'
    return
  }
  Add-Type -AssemblyName System.IO.Compression
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  if (-not (Test-Path -LiteralPath $AppSkillsDir)) { New-Item -ItemType Directory -Path $AppSkillsDir -Force | Out-Null }
  $made = 0
  foreach ($name in $AppSkills) {
    $source = Join-Path (Join-Path (Join-Path $RepoDir 'global') 'skills') $name
    if (-not (Test-Path -LiteralPath $source)) { continue }
    $zipPath = Join-Path $AppSkillsDir ($name + '.zip')
    if (Test-Path -LiteralPath $zipPath) { Remove-Item -LiteralPath $zipPath -Force }
    $base = (Resolve-Path -LiteralPath $source).Path
    $zip = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
      foreach ($file in (Get-ChildItem -LiteralPath $base -Recurse -File)) {
        # Forward slashes, so the zip opens the same way on every system.
        $entry = $name + '/' + ($file.FullName.Substring($base.Length).TrimStart([char[]]@('\', '/')) -replace '\\', '/')
        [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file.FullName, $entry)
      }
    } finally {
      $zip.Dispose()
    }
    $made++
  }
  Add-Result 'ok' 'app skills' "$made zip files in $AppSkillsDir"
  Add-Manual "Upload the zip files in $AppSkillsDir as skills in the Claude app, so Claude chat follows the same prompt rules. Optional: upload the SENTINEL audit skill from https://github.com/shreyas-tech7/sentinel (skill/ folder) for deep audits in chat."
}

# ---------- report ----------
function Write-Report {
  if ($DryRun) {
    Write-Section 'Dry run finished'
    Write-Host '  Nothing changed. Run again without -DryRun to install.'
    return
  }
  $installed = @($script:Results | Where-Object { $_.Status -eq 'ok' } | ForEach-Object { $_.Item })
  $failedItems = @($script:Results | Where-Object { $_.Status -eq 'failed' } | ForEach-Object { $_.Item })
  $sb = New-Object System.Text.StringBuilder
  [void]$sb.AppendLine('# Stack setup report')
  [void]$sb.AppendLine('')
  [void]$sb.AppendLine("- Stack: claude-orchestrator-stack $StackVersion")
  [void]$sb.AppendLine("- Date: $Stamp")
  [void]$sb.AppendLine("- OS: $($script:OsName)")
  [void]$sb.AppendLine("- Profile: $StackProfile")
  [void]$sb.AppendLine("- Config folder: $ClaudeDir")
  [void]$sb.AppendLine("- Repo: $RepoDir")
  [void]$sb.AppendLine("- Log: $LogFile")
  [void]$sb.AppendLine('')
  [void]$sb.AppendLine('## Results')
  [void]$sb.AppendLine('')
  [void]$sb.AppendLine('| Status | Item | Detail |')
  [void]$sb.AppendLine('|---|---|---|')
  foreach ($r in $script:Results) { [void]$sb.AppendLine("| $($r.Status) | $($r.Item) | $($r.Detail) |") }
  [void]$sb.AppendLine('')
  [void]$sb.AppendLine('## Manual steps')
  [void]$sb.AppendLine('')
  if ($script:Manual.Count -eq 0) { [void]$sb.AppendLine('None.') }
  $n = 1
  foreach ($m in $script:Manual) { [void]$sb.AppendLine("$n. $m"); $n++ }
  [void]$sb.AppendLine('')
  [void]$sb.AppendLine('## Next steps')
  [void]$sb.AppendLine('')
  [void]$sb.AppendLine("- Run the checks: powershell -ExecutionPolicy Bypass -File `"$RepoDir\install\verify.ps1`" -Profile $StackProfile")
  [void]$sb.AppendLine('- Open Claude Code in a project and run /project-init.')
  [void]$sb.AppendLine("- Read $RepoDir\docs\02-workflow-cycle.md for the daily loop.")
  [void]$sb.AppendLine('')
  [void]$sb.AppendLine('## Handover prompt for Claude chat')
  [void]$sb.AppendLine('')
  [void]$sb.AppendLine('```text')
  [void]$sb.AppendLine("I installed claude-orchestrator-stack $StackVersion on $($script:OsName) with the $StackProfile profile.")
  if ($installed.Count -gt 0) { [void]$sb.AppendLine('Installed or updated: ' + ($installed -join ', ')) } else { [void]$sb.AppendLine('Installed or updated: nothing new') }
  if ($failedItems.Count -gt 0) { [void]$sb.AppendLine('Failed: ' + ($failedItems -join ', ')) } else { [void]$sb.AppendLine('Failed: none') }
  [void]$sb.AppendLine('Walk me through the manual steps one at a time, then help me plan my first project with the prompt-builder rules. Do not ask me questions you can answer from this message.')
  [void]$sb.AppendLine('```')
  Write-Utf8 $ReportFile $sb.ToString()
  Write-Section 'Done'
  Write-Host "  Report: $ReportFile"
  if ($script:Failed -gt 0) { Write-Host "  $($script:Failed) item(s) failed. See the report and $LogFile." }
}

# ---------- main ----------
function Invoke-SafeStep([string]$Name, [scriptblock]$Body) {
  if (-not (Test-Step $Name)) { return }
  try { & $Body }
  catch { Add-Result 'failed' $Name ($_.Exception.Message) }
}

Invoke-Preflight
Invoke-SafeStep 'config' { Invoke-ConfigStep }
Invoke-SafeStep 'plugins' { Invoke-PluginsStep }
Invoke-SafeStep 'skills' { Invoke-SkillsStep }
Invoke-SafeStep 'clis' { Invoke-ClisStep }
Invoke-SafeStep 'mcp' { Invoke-McpStep }
Invoke-SafeStep 'app-skills' { Invoke-AppSkillsStep }
Write-Report

if ($script:Failed -gt 0) { exit 1 }
exit 0
