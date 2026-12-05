<#
.SYNOPSIS
  One-time interactive setup of a developer computer for Keyboard Run. Run from the cloned repository:
    powershell -ExecutionPolicy Bypass -File tools\Setup-Developer.ps1
  Changes only: this repository (CLAUDE.local.md, repo-local git settings, local develop branch, tools\kr-mcp\node_modules),
  and - after you agree - the "keyboard-run" entry of Claude Desktop's config (backed up first, other servers kept).
  Installs GitHub CLI, Node.js and Rokit with winget only after you answer yes. Never prints tokens.
#>
. "$PSScriptRoot\common.ps1"
$root = $script:RepoRoot
$mcp = Join-Path $root 'tools\kr-mcp'

function Confirm-Step([string]$Question) { (Read-Host "$Question [y/N]") -match '^(y|yes)$' }
function Update-SessionPath {
    $env:Path = "$env:USERPROFILE\.rokit\bin;" + [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + [Environment]::GetEnvironmentVariable('Path', 'Machine')
}
function Step([string]$Text) { Write-Host ''; Write-Host "== $Text ==" }

Write-Host '=== Keyboard Run developer setup ==='
Write-Host "Repository detected: $root"
if (-not (Test-Path (Join-Path $root '.git'))) { Write-Host 'This folder is not a git clone. Clone the repository with GitHub Desktop first.'; exit 1 }

Step '1/8 Git and GitHub CLI (tasks, messages, reservations, git login)'
# GitHub Desktop ships its own private git; the scripts and the MCP server need git on PATH.
if (-not (Get-Command git -ErrorAction SilentlyContinue) -and (Confirm-Step 'Git for Windows is missing (GitHub Desktop''s built-in git is not usable by scripts). Install it with winget now?')) { winget install --id Git.Git -e --source winget; Update-SessionPath }
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Write-Host 'Git is required. Install Git for Windows (https://git-scm.com/download/win), open a new terminal and run this script again.'; exit 1 }
if (-not (Get-GhPath) -and (Confirm-Step 'GitHub CLI (gh) is missing. Install it with winget now?')) { winget install --id GitHub.cli -e --source winget; Update-SessionPath }
$gh = Get-GhPath
if ($gh -and -not (Test-GhReady)) {
    Write-Host 'A browser window opens: sign in with YOUR GitHub account. Choose HTTPS and answer Yes to "Authenticate Git".'
    & $gh auth login --hostname github.com --git-protocol https --web
}
if ($gh -and (Test-GhReady)) { & $gh auth setup-git | Out-Null; Write-Host 'OK: GitHub CLI logged in; git uses it for credentials.' }
else { Write-Host 'WARNING: GitHub CLI not ready. Coordination tools will not work until you run: gh auth login' }

Step '2/8 Node.js and MCP server dependencies'
if (-not (Get-Command node -ErrorAction SilentlyContinue) -and (Confirm-Step 'Node.js is missing (needed by the Keyboard Run MCP server). Install Node.js LTS with winget now?')) {
    winget install --id OpenJS.NodeJS.LTS -e --source winget; Update-SessionPath
}
$node = Get-Command node -ErrorAction SilentlyContinue
if ($node) {
    Push-Location $mcp; & npm ci --no-audit --no-fund --loglevel=error; $npmOk = ($LASTEXITCODE -eq 0); Pop-Location
    if ($npmOk) { Write-Host "OK: dependencies installed (node $(& $node.Source --version))." } else { Write-Host 'ERROR: npm ci failed; see the output above.' }
} else { Write-Host 'WARNING: Node.js missing; the MCP server cannot run.' }

Step '3/8 Agent identity'
Write-Host 'Your agent number only identifies you in logs, tasks and messages. Every agent may work on any part of the game.'
Write-Host 'Use the number the project owner gave you, so no two computers share one.'
$current = Get-AgentId
$agent = $null
while (-not $agent) {
    $q = 'Which agent number is this computer (1, 2 or 3)?'
    if ($current) { $q += " (Enter keeps $current)" }
    $a = Read-Host $q
    if (-not $a -and $current) { $agent = $current } elseif ($a -match '^[123]$') { $agent = [int]$a } else { Write-Host 'Type 1, 2 or 3.' }
}
if ($node) { & $node.Source (Join-Path $mcp 'src\cli.mjs') set-identity $agent }
else { [IO.File]::WriteAllText((Join-Path $root 'CLAUDE.local.md'), "agent: $agent`n", (New-Object Text.UTF8Encoding $false)); Write-Host "Identity set: Agent $agent" }

Step '4/8 Repository settings (this repository only)'
Invoke-RepoGit config pull.ff only | Out-Null
Invoke-RepoGit config fetch.prune true | Out-Null
Invoke-RepoGit config push.autoSetupRemote true | Out-Null
Invoke-RepoGit config core.hooksPath tools/git-hooks | Out-Null  # pre-push guard: no pushes to main/develop, no force pushes
if (-not (Invoke-RepoGit config user.name)) { $n = Read-Host 'Name for your commits'; if ($n) { Invoke-RepoGit config user.name $n | Out-Null } }
if (-not (Invoke-RepoGit config user.email)) { $e = Read-Host 'Email for your commits (your GitHub email or noreply address)'; if ($e) { Invoke-RepoGit config user.email $e | Out-Null } }
$s = Get-SyncStatus
if (-not $s.FetchOk) { Write-Host 'WARNING: git fetch failed. Accept the repository invitation and check your GitHub login.' }
Invoke-RepoGit rev-parse --verify --quiet refs/heads/develop | Out-Null
if ($script:GitExit -ne 0) { Invoke-RepoGit branch --track develop origin/develop | Out-Null; if ($script:GitExit -eq 0) { Write-Host 'Created local develop tracking origin/develop.' } }
if ($s.Branch -eq 'main' -and $s.Dirty.Count -eq 0) { Invoke-RepoGit switch -q develop | Out-Null; Write-Host 'Switched to develop.' }

Step '5/8 Claude Desktop: add the Keyboard Run MCP server'
if ($node -and $npmOk) {
    if (Get-Process -Name 'Claude' -ErrorAction SilentlyContinue) {
        Write-Host 'Claude Desktop is running. Quit it completely now (tray icon near the clock > Quit), then press Enter.'
        [void](Read-Host)
    }
    if (Confirm-Step 'Add "keyboard-run" to Claude Desktop config? (backup first; Filesystem, Roblox Studio and other servers are kept)') {
        & $node.Source (Join-Path $mcp 'src\install.mjs')
    } else { Write-Host 'Skipped. Run later: node tools\kr-mcp\src\install.mjs' }
} else { Write-Host 'Skipped: Node.js or dependencies missing.' }

Step '6/8 Rojo toolchain'
Update-SessionPath
if (-not (Get-Command rokit -ErrorAction SilentlyContinue) -and (Confirm-Step 'Rokit (installs the pinned Rojo version) is missing. Install it with winget now?')) {
    winget install --id Rojo.Rokit -e --source winget; Update-SessionPath
    if (Get-Command rokit -ErrorAction SilentlyContinue) { rokit self-install; Update-SessionPath }
}
if (Get-Command rokit -ErrorAction SilentlyContinue) {
    Push-Location $root; rokit install; Pop-Location
    Write-Host 'Install the Rojo Studio plugin once (Studio closed): rojo plugin install'
}

Step '7/8 Apps'
foreach ($app in @(@('GitHub Desktop', "$env:LOCALAPPDATA\GitHubDesktop"), @('Obsidian', "$env:LOCALAPPDATA\Programs\Obsidian"), @('Roblox Studio', "$env:LOCALAPPDATA\Roblox\Versions"))) {
    if (Test-Path $app[1]) { Write-Host "Found $($app[0])." } else { Write-Host "Missing $($app[0]); install it before working." }
}

Step '8/8 Verification'
& "$PSScriptRoot\Test-Environment.ps1"
Write-Host ''
Write-Host 'Next:'
Write-Host '  1. Start Claude Desktop again.'
Write-Host '  2. Open docs as an Obsidian vault.'
Write-Host '  3. Paste the start prompt from docs\Agent Start Prompt.md into a new Claude chat.'
