# Shared helpers for Keyboard Run tools. Dot-source it: . "$PSScriptRoot\common.ps1"
# Windows PowerShell 5.1 compatible. Keep this file ASCII-only.

$ErrorActionPreference = 'Continue'   # native git writes to stderr; we check exit codes instead
$env:GIT_TERMINAL_PROMPT = '0'        # never hang on a credential prompt
$env:GCM_INTERACTIVE = 'never'
$script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$script:GitExit = 0

function Invoke-RepoGit {
    $out = & git -C $script:RepoRoot @args 2>$null
    $script:GitExit = $LASTEXITCODE
    $out
}

function Get-AgentId {
    $f = Join-Path $script:RepoRoot 'CLAUDE.local.md'
    if (Test-Path $f) {
        $m = [regex]::Match((Get-Content $f -Raw), '(?m)^agent:\s*([123])\s*$')
        if ($m.Success) { return [int]$m.Groups[1].Value }
    }
    if ($env:KR_AGENT -match '^[123]$') { return [int]$env:KR_AGENT }
    return $null
}

function Get-GhPath {
    $c = Get-Command gh -ErrorAction SilentlyContinue
    if ($c) { return $c.Source }
    foreach ($p in "$env:ProgramFiles\GitHub CLI\gh.exe", "$env:LOCALAPPDATA\Programs\GitHub CLI\gh.exe") {
        if (Test-Path $p) { return $p }
    }
    return $null
}

function Test-GhReady {
    $gh = Get-GhPath
    if (-not $gh) { return $false }
    & $gh auth status 2>$null | Out-Null
    return ($LASTEXITCODE -eq 0)
}

# Read-only status. Fetch updates remote-tracking refs only; it never touches the working tree.
function Get-SyncStatus([switch]$NoFetch) {
    $s = [ordered]@{ Branch = ''; Dirty = @(); Upstream = ''; Ahead = 0; Behind = 0; BehindDevelop = $null; FetchOk = $null }
    if (-not $NoFetch) {
        Invoke-RepoGit fetch --prune --quiet origin | Out-Null
        $s.FetchOk = ($script:GitExit -eq 0)
    }
    $s.Branch = [string](Invoke-RepoGit rev-parse --abbrev-ref HEAD)
    $s.Dirty = @(Invoke-RepoGit status --porcelain)
    $up = Invoke-RepoGit rev-parse --abbrev-ref --symbolic-full-name '@{u}'
    if ($script:GitExit -eq 0 -and $up) {
        $s.Upstream = [string]$up
        $c = ([string](Invoke-RepoGit rev-list --left-right --count "HEAD...$up")) -split '\s+'
        if ($c.Count -ge 2) { $s.Ahead = [int]$c[0]; $s.Behind = [int]$c[1] }
    }
    $d = Invoke-RepoGit rev-list --count 'HEAD..origin/develop'
    if ($script:GitExit -eq 0) { $s.BehindDevelop = [int]$d }
    [pscustomobject]$s
}

# Runs the Keyboard Run MCP command-line interface (same logic as the MCP tools). Returns $null if unavailable.
function Invoke-KrCli([string[]]$CliArgs) {
    $node = Get-Command node -ErrorAction SilentlyContinue
    $cli = Join-Path $script:RepoRoot 'tools\kr-mcp\src\cli.mjs'
    if (-not $node -or -not (Test-Path (Join-Path $script:RepoRoot 'tools\kr-mcp\node_modules'))) { return $null }
    $out = & $node.Source $cli @CliArgs 2>&1
    if ($LASTEXITCODE -ne 0) { return $null }
    $out -join "`n"
}
