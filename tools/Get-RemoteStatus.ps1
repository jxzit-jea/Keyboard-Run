<#
.SYNOPSIS
  Fetch and report how this clone differs from GitHub. Read-only by default.
.PARAMETER FastForward
  If the working tree is clean and the branch is only behind its upstream, fast-forward it.
  Never merges into a dirty tree and never creates merge commits.
.PARAMETER Watch
  Background checker: re-fetch every -IntervalMinutes and print only when something changed.
  Read-only; stop with Ctrl+C. Do not combine with any other auto-sync tool.
#>
param([switch]$FastForward, [switch]$Watch, [int]$IntervalMinutes = 10)
. "$PSScriptRoot\common.ps1"

function Show-Status($s) {
    $time = Get-Date -Format 'yyyy-MM-dd HH:mm'
    Write-Host "[$time] branch $($s.Branch) | fetch $(if ($s.FetchOk) { 'ok' } else { 'FAILED (offline or not logged in)' })"
    Write-Host "  uncommitted files: $($s.Dirty.Count)"
    if ($s.Upstream) { Write-Host "  vs $($s.Upstream): ahead $($s.Ahead), behind $($s.Behind)" }
    else { Write-Host '  no upstream yet (push with tools/Sync-Work.ps1)' }
    if ($null -ne $s.BehindDevelop) { Write-Host "  new commits on origin/develop not in this branch: $($s.BehindDevelop)" }
}

if ($Watch) {
    $last = ''
    while ($true) {
        $s = Get-SyncStatus
        $key = "$($s.Branch)|$($s.Behind)|$($s.BehindDevelop)|$($s.FetchOk)"
        if ($key -ne $last) { Show-Status $s; $last = $key }
        Start-Sleep -Seconds ([Math]::Max(1, $IntervalMinutes) * 60)
    }
}

$s = Get-SyncStatus
Show-Status $s

if ($FastForward) {
    if ($s.Dirty.Count -gt 0) { Write-Host 'Not fast-forwarding: working tree has uncommitted changes.'; exit 1 }
    if (-not $s.Upstream) { Write-Host 'Not fast-forwarding: branch has no upstream.'; exit 1 }
    if ($s.Behind -eq 0) { Write-Host 'Already up to date.'; exit 0 }
    if ($s.Ahead -gt 0) { Write-Host 'Branch has diverged from its upstream. Resolve by hand; nothing changed.'; exit 1 }
    Invoke-RepoGit merge --ff-only '@{u}' | Out-Null
    if ($script:GitExit -ne 0) { Write-Host 'Fast-forward failed; nothing changed.'; exit 1 }
    Write-Host "Fast-forwarded $($s.Branch) by $($s.Behind) commit(s)."
}
