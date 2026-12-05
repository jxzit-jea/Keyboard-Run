<#
.SYNOPSIS
  Commit your own finished work on a feature branch and push it. Never force-pushes.
.DESCRIPTION
  - Refuses main, develop and detached HEAD.
  - Stages only the -Paths you name (or everything with -All -Yes after you checked the list).
  - Refuses secret-looking files and CLAUDE.local.md.
  - If the remote branch moved, fast-forwards only; a divergence stops for a human.
.EXAMPLE
  tools/Sync-Work.ps1 -Message "a2: keyboard terrain tiles" -Paths src/server/World, "docs/Logs/Agent 2"
#>
param(
    [string]$Message,
    [string[]]$Paths,
    [switch]$All,
    [switch]$Yes,
    [switch]$PushOnly
)
. "$PSScriptRoot\common.ps1"

$branch = [string](Invoke-RepoGit rev-parse --abbrev-ref HEAD)
if ($branch -in 'main', 'develop', 'HEAD') {
    Write-Host "Refusing to commit on '$branch'. Create a feature branch: git switch -c aN/<issue>-<name> origin/develop"
    exit 1
}
$agent = Get-AgentId
if ($agent -and $branch -notlike "a$agent/*") { Write-Host "Warning: branch '$branch' does not use your prefix a$agent/." }

if (-not $PushOnly) {
    if (-not $Message) { Write-Host 'Give -Message.'; exit 1 }
    $status = @(Invoke-RepoGit status --porcelain)
    if (-not $Paths -and -not $All) {
        Write-Host 'Uncommitted files:'; $status | ForEach-Object { Write-Host "  $_" }
        Write-Host 'Name the files that are yours with -Paths, or use -All -Yes after checking the list above.'
        exit 1
    }
    if ($All -and -not $Yes) {
        Write-Host 'Files that -All would stage:'; $status | ForEach-Object { Write-Host "  $_" }
        Write-Host 'Re-run with -All -Yes if every file above is part of this work.'
        exit 1
    }
    if ($All) { Invoke-RepoGit add -A | Out-Null } else { Invoke-RepoGit add -- @Paths | Out-Null }
    if ($script:GitExit -ne 0) { Write-Host 'git add failed; check the paths.'; exit 1 }

    $staged = @(Invoke-RepoGit diff --cached --name-only)
    $bad = @($staged | Where-Object { $_ -match '(^|/)(CLAUDE\.local\.md|\.env(\..*)?|.*\.(pem|key|pfx|p12|secret|cookie)|credentials.*\.json)$' })
    if ($bad.Count) {
        Invoke-RepoGit reset -q -- @bad | Out-Null
        Write-Host "Refused secret or local files (unstaged them): $($bad -join ', ')"
        exit 1
    }
    if (-not $staged.Count) { Write-Host 'Nothing staged.'; exit 1 }

    Invoke-RepoGit commit -q -m $Message | Out-Null
    if ($script:GitExit -ne 0) { Write-Host 'Commit failed (hooks or empty commit).'; exit 1 }
    Write-Host "Committed $($staged.Count) file(s) on $branch."
}

Invoke-RepoGit fetch --quiet origin | Out-Null
if ($script:GitExit -ne 0) { Write-Host 'Fetch failed: offline or not logged in (gh auth login; gh auth setup-git). Commit kept locally.'; exit 1 }
$remote = Invoke-RepoGit rev-parse --verify --quiet "refs/remotes/origin/$branch"
if ($remote) {
    $behind = [int](Invoke-RepoGit rev-list --count "HEAD..origin/$branch")
    if ($behind -gt 0) {
        Invoke-RepoGit merge --ff-only "origin/$branch" | Out-Null
        if ($script:GitExit -ne 0) {
            Write-Host "origin/$branch has commits you do not have and the branches diverged. Not pushing. Resolve by hand; never force-push."
            exit 1
        }
    }
}
Invoke-RepoGit push -u origin HEAD | Out-Null
if ($script:GitExit -ne 0) { Write-Host 'Push failed. Commit kept locally.'; exit 1 }
Write-Host "Pushed $branch. Open a pull request into develop (gh pr create --base develop) when the task is done."
