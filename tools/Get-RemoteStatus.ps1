<#
.SYNOPSIS
  Fetch and report how this clone differs from GitHub. Read-only by default.
.PARAMETER FastForward
  If the working tree is clean and the branch is only behind its upstream, fast-forward it.
  Never merges into a dirty tree and never creates merge commits.
.PARAMETER Watch
  Background checker: re-fetch every -IntervalMinutes and print only when something changed.
  Read-only; stop with Ctrl+C. Do not combine with any other auto-sync tool.
  Runs only while this PowerShell window is open; it is not a Windows service.
.PARAMETER Notify
  With -Watch: also show a Windows tray notification when remote changes appear.
#>
param([switch]$FastForward, [switch]$Watch, [switch]$Notify, [int]$IntervalMinutes = 10)
. "$PSScriptRoot\common.ps1"

function Show-Status($s) {
    $time = Get-Date -Format 'yyyy-MM-dd HH:mm'
    Write-Host "[$time] branch $($s.Branch) | fetch $(if ($s.FetchOk) { 'ok' } else { 'FAILED (offline or not logged in)' })"
    Write-Host "  uncommitted files: $($s.Dirty.Count)"
    if ($s.Upstream) { Write-Host "  vs $($s.Upstream): ahead $($s.Ahead), behind $($s.Behind)" }
    else { Write-Host '  no upstream yet (push with the MCP tool push_current_branch or GitHub Desktop)' }
    if ($null -ne $s.BehindDevelop) { Write-Host "  new commits on origin/develop not in this branch: $($s.BehindDevelop)" }
}

function Show-Toast([string]$Text) {
    Add-Type -AssemblyName System.Windows.Forms
    $n = New-Object System.Windows.Forms.NotifyIcon
    $n.Icon = [System.Drawing.SystemIcons]::Information; $n.Visible = $true
    $n.ShowBalloonTip(10000, 'Keyboard Run', $Text, 'Info'); Start-Sleep -Seconds 10; $n.Dispose()
}

if ($Watch) {
    $last = ''
    Write-Host "Watching every $IntervalMinutes min (read-only). Ctrl+C stops."
    while ($true) {
        $s = Get-SyncStatus
        $key = "$($s.Branch)|$($s.Behind)|$($s.BehindDevelop)|$($s.FetchOk)"
        if ($key -ne $last) {
            Show-Status $s
            if ($Notify -and $last -and ($s.Behind -gt 0 -or $s.BehindDevelop -gt 0)) { Show-Toast "Remote changes: behind upstream $($s.Behind), behind develop $($s.BehindDevelop). Update when your tree is clean." }
            $last = $key
        }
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
