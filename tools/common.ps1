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

function Write-Utf8File([string]$Path, [string]$Text) {
    $dir = Split-Path $Path
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
    [IO.File]::WriteAllText($Path, $Text.Replace("`r`n", "`n"), (New-Object Text.UTF8Encoding $false))
}

function Get-Slug([string]$Text) {
    $s = ($Text.ToLower() -replace '[^a-z0-9]+', '-').Trim('-')
    if ($s.Length -gt 40) { $s = $s.Substring(0, 40).Trim('-') }
    if (-not $s) { $s = 'note' }
    $s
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

function Get-MessageField([string]$Text, [string]$Key) {
    $m = [regex]::Match($Text, "(?m)^${Key}:\s*(.*?)\s*$")
    if ($m.Success) { return $m.Groups[1].Value }
    return ''
}

function Get-OpenMessages([int]$Agent) {
    $dir = Join-Path $script:RepoRoot "docs\Messages\Agent $Agent"
    if (-not (Test-Path $dir)) { return @() }
    @(Get-ChildItem $dir -Filter *.md | Where-Object { $_.Name -ne 'README.md' } | ForEach-Object {
        $t = Get-Content $_.FullName -Raw
        $status = Get-MessageField $t 'status'
        if ($status -notin 'done', 'rejected', 'closed') {
            [pscustomobject]@{
                File = $_.Name; From = (Get-MessageField $t 'from'); Priority = (Get-MessageField $t 'priority')
                Status = $status; Task = (Get-MessageField $t 'task'); Path = $_.FullName
            }
        }
    })
}

function Get-AgentIssues([int]$Agent) {
    if (-not (Test-GhReady)) { return $null }
    $gh = Get-GhPath
    $json = & $gh issue list --repo jxzit-jea/Keyboard-Run --label "agent-$Agent" --state open --limit 20 --json number,title,labels 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $json) { return $null }
    # Leading comma keeps an empty list as an array, so callers can tell "none" from "unavailable" ($null).
    $parsed = ($json -join "`n") | ConvertFrom-Json   # PS 5.1 emits a JSON array as one object
    return , @($parsed | ForEach-Object { $_ })
}
