<#
.SYNOPSIS
  Install OR update a developer computer for Keyboard Run. Safe to run again after every pull.
  Easiest: double-click Setup-KeyboardRun.cmd in the repository folder. Or:
    powershell -ExecutionPolicy Bypass -File tools\Setup-Developer.ps1 [-Agent 1|2|3] [-Yes]
.DESCRIPTION
  Works from wherever this clone lives (the path is detected; nothing is hard-coded).
  Changes only: this repository (CLAUDE.local.md, repo-local git settings, switching to main, tools\kr-mcp\node_modules),
  and - after you agree - Claude Desktop's config: the "keyboard-run" entry (backup first; Filesystem, Roblox Studio and all
  other servers kept; duplicate Keyboard Run entries from old clones removed) and, only if nothing gives Claude access to
  this folder yet, a "filesystem" entry for this clone.
  Installs Git, GitHub CLI, Node.js and Rokit with winget only after you answer yes. Never prints or stores tokens.
.PARAMETER Agent
  This computer's agent number (1, 2 or 3). Asked if missing.
.PARAMETER Yes
  Answer yes to every install/config question (used for unattended updates).
#>
param([ValidateSet(1, 2, 3)][int]$Agent, [switch]$Yes)
. "$PSScriptRoot\common.ps1"
$root = $script:RepoRoot
$mcp = Join-Path $root 'tools\kr-mcp'
$cli = Join-Path $mcp 'src\cli.mjs'

function Confirm-Step([string]$Question) { if ($Yes) { Write-Host "$Question -> yes (-Yes)"; return $true }; (Read-Host "$Question [y/N]") -match '^(y|yes)$' }
function Update-SessionPath {
    $env:Path = "$env:USERPROFILE\.rokit\bin;" + [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + [Environment]::GetEnvironmentVariable('Path', 'Machine')
}
function Step([string]$Text) { Write-Host ''; Write-Host "== $Text ==" }
function Invoke-Kr([string[]]$CliArgs) { if ($node -and $npmOk) { & $node.Source $cli @CliArgs } }

Write-Host '=== Keyboard Run setup / update ==='
Write-Host "Repository detected: $root"
if (-not (Test-Path (Join-Path $root '.git'))) { Write-Host 'This folder is not a git clone. Clone jxzit-jea/Keyboard-Run with GitHub Desktop first.'; exit 1 }

Step '1/8 Git and GitHub CLI (git login, tasks, messages, reservations)'
# GitHub Desktop ships its own private git; the scripts and the MCP server need git on PATH.
if (-not (Get-Command git -ErrorAction SilentlyContinue) -and (Confirm-Step 'Git for Windows is missing (GitHub Desktop''s built-in git is not usable by scripts). Install it with winget now?')) { winget install --id Git.Git -e --source winget; Update-SessionPath }
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Write-Host 'Git is required. Install Git for Windows (https://git-scm.com/download/win), open a new terminal and run this script again.'; exit 1 }
if (-not (Get-GhPath) -and (Confirm-Step 'GitHub CLI (gh) is missing. Install it with winget now?')) { winget install --id GitHub.cli -e --source winget; Update-SessionPath }
$gh = Get-GhPath
if ($gh -and -not (Test-GhReady)) {
    Write-Host 'A browser window opens: sign in with YOUR GitHub account. Choose HTTPS and answer Yes to "Authenticate Git".'
    & $gh auth login --hostname github.com --git-protocol https --web
}
if ($gh -and (Test-GhReady)) { & $gh auth setup-git | Out-Null; Write-Host 'OK: GitHub CLI logged in; git uses it for credentials (token stays in the Windows credential store).' }
else { Write-Host 'WARNING: GitHub CLI not ready. Coordination tools will not work until you run: gh auth login' }

Step '2/8 Node.js and Keyboard Run MCP server dependencies'
if (-not (Get-Command node -ErrorAction SilentlyContinue) -and (Confirm-Step 'Node.js is missing (needed by the Keyboard Run MCP server). Install Node.js LTS with winget now?')) {
    winget install --id OpenJS.NodeJS.LTS -e --source winget; Update-SessionPath
}
$node = Get-Command node -ErrorAction SilentlyContinue
$npmOk = $false
if ($node) {
    Push-Location $mcp; & npm ci --no-audit --no-fund --loglevel=error; $npmOk = ($LASTEXITCODE -eq 0); Pop-Location
    if ($npmOk) { Write-Host "OK: dependencies installed (node $(& $node.Source --version))." } else { Write-Host 'ERROR: npm ci failed; see the output above.' }
} else { Write-Host 'WARNING: Node.js missing; the MCP server cannot run.' }

Step '3/8 Agent identity'
Write-Host 'The agent number only identifies you in logs, tasks and messages. Every agent may work on any part of the game.'
Write-Host 'Use the number the project owner gave you, so no two computers share one.'
$current = Get-AgentId
if ($Agent -and $current -and $Agent -ne $current) { Write-Host "This computer was Agent $current; changing to Agent $Agent as requested." }
if (-not $Agent) {
    while (-not $Agent) {
        $q = 'Which agent number is this computer (1, 2 or 3)?'
        if ($current) { $q += " (Enter keeps $current)" }
        $a = Read-Host $q
        if (-not $a -and $current) { $Agent = $current } elseif ($a -match '^[123]$') { $Agent = [int]$a } else { Write-Host 'Type 1, 2 or 3.' }
    }
}
if ($node) { & $node.Source $cli set-identity $Agent }
else { [IO.File]::WriteAllText((Join-Path $root 'CLAUDE.local.md'), "agent: $Agent`n", (New-Object Text.UTF8Encoding $false)); Write-Host "Identity set: Agent $Agent" }

Step '4/8 Repository: settings and the single main branch'
Invoke-RepoGit config --unset pull.ff | Out-Null          # older setups used ff-only; main now merges when both sides have commits
Invoke-RepoGit config pull.rebase false | Out-Null         # never rebase shared work
Invoke-RepoGit config fetch.prune true | Out-Null
Invoke-RepoGit config http.postBuffer 524288000 | Out-Null # large assets push reliably over HTTPS
Invoke-RepoGit config core.hooksPath tools/git-hooks | Out-Null  # pre-push guard: main only, no force pushes
if (-not (Invoke-RepoGit config user.name)) { $n = Read-Host 'Name for your commits'; if ($n) { Invoke-RepoGit config user.name $n | Out-Null } }
if (-not (Invoke-RepoGit config user.email)) { $e = Read-Host 'Email for your commits (your GitHub email or noreply address)'; if ($e) { Invoke-RepoGit config user.email $e | Out-Null } }
$s = Get-SyncStatus
if (-not $s.FetchOk) { Write-Host 'WARNING: git fetch failed. Accept the repository invitation and check your GitHub login.' }
if (-not $s.OnMain) {
    if ($s.TrackedDirty -gt 0) { Write-Host "WARNING: this clone is on '$($s.Branch)' with uncommitted changes. Nothing was changed. Commit or set them aside in GitHub Desktop, then run this script again to move to main." }
    elseif ($npmOk) { Invoke-Kr @('switch_to_main') | Out-Host }
    else { Invoke-RepoGit switch main | Out-Null; if ($script:GitExit -eq 0) { Write-Host 'Switched to main.' } }
}
$s = Get-SyncStatus -NoFetch
if ($s.OnMain -and $s.Behind -gt 0) {
    if ($s.TrackedDirty -gt 0) { Write-Host "main is $($s.Behind) commit(s) behind GitHub, but you have uncommitted changes: not pulling. Commit them (or ask your agent), then pull." }
    elseif ($s.Ahead -gt 0) { Write-Host "main is $($s.Behind) behind and $($s.Ahead) ahead of GitHub: ask your agent to run pull_latest_changes (it checks for conflicts first)." }
    else { Invoke-RepoGit merge --ff-only origin/main | Out-Null; if ($script:GitExit -eq 0) { Write-Host "Updated main: pulled $($s.Behind) commit(s)." } }
} elseif ($s.OnMain) { Write-Host 'OK: on main.' }
# Old local branches (develop, aN/...) only confuse GitHub Desktop now. Delete only those fully contained in origin/main.
$old = @(Invoke-RepoGit for-each-ref --format='%(refname:short)' refs/heads | Where-Object { $_ -and $_ -ne 'main' })
if ($old.Count) {
    $merged = @($old | Where-Object { Invoke-RepoGit merge-base --is-ancestor $_ origin/main | Out-Null; $script:GitExit -eq 0 })
    $kept = @($old | Where-Object { $merged -notcontains $_ })
    if ($merged.Count -and (Confirm-Step "Delete old local branches already contained in main ($($merged -join ', '))? Nothing is lost")) {
        foreach ($b in $merged) { Invoke-RepoGit branch -d $b | Out-Null; if ($script:GitExit -eq 0) { Write-Host "  deleted local $b" } }
    }
    if ($kept.Count) { Write-Host "Kept local branches with work that is NOT in main: $($kept -join ', '). Tell the project owner; never delete them blindly." }
}

Step '5/8 Claude Desktop: Keyboard Run MCP (Filesystem and Roblox Studio connections are kept)'
if ($node -and $npmOk) {
    if (Get-Process -Name 'Claude' -ErrorAction SilentlyContinue) {
        Write-Host 'Claude Desktop is running. Quit it completely now (tray icon near the clock > Quit), then press Enter.'
        if (-not $Yes) { [void](Read-Host) }
    }
    & $node.Source (Join-Path $mcp 'src\install.mjs') --dry-run | Out-Host
    if (Confirm-Step 'Apply this to Claude Desktop config? (backup first; other servers kept)') {
        $fsArg = @()
        if (Confirm-Step 'Make sure Claude Desktop can read and edit this repository folder (adds "filesystem" only if no existing server already covers it)?') { $fsArg = @('--add-filesystem') }
        & $node.Source (Join-Path $mcp 'src\install.mjs') @fsArg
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

Step '7/8 Apps and the Obsidian vault'
foreach ($app in @(@('GitHub Desktop', "$env:LOCALAPPDATA\GitHubDesktop"), @('Obsidian', "$env:LOCALAPPDATA\Programs\Obsidian"), @('Roblox Studio', "$env:LOCALAPPDATA\Roblox\Versions"), @('Claude Desktop', "$env:LOCALAPPDATA\AnthropicClaude"))) {
    if (Test-Path $app[1]) { Write-Host "Found $($app[0])." } else { Write-Host "Not found at the usual place: $($app[0]) (install it if you do not have it)." }
}
$docs = Join-Path $root 'docs'
$obs = Join-Path $env:APPDATA 'obsidian\obsidian.json'
$vaultOpen = (Test-Path $obs) -and ((Get-Content $obs -Raw) -match [regex]::Escape(($docs -replace '\\', '\\')))
if ($vaultOpen) { Write-Host "OK: Obsidian knows the vault $docs" } else { Write-Host "Open the vault once in Obsidian: Open folder as vault > $docs" }

Step '8/8 Verification'
& "$PSScriptRoot\Test-Environment.ps1"
Write-Host ''
Write-Host 'Next:'
Write-Host '  1. Start Claude Desktop again (fully quit it first if it was open).'
Write-Host '  2. Open docs as an Obsidian vault (once).'
Write-Host '  3. Paste the start prompt from docs\Agent Start Prompt.md into a new Claude chat.'
