<#
.SYNOPSIS
  Fetch and report how this clone's main differs from GitHub's main. Read-only by default.
.PARAMETER FastForward
  If on main, the working tree is clean and you have no unpushed commits, fast-forward main to origin/main.
  Never merges into a dirty tree and never creates merge commits (use the MCP tool pull_latest_changes for that).
.PARAMETER Watch
  Background checker: re-fetch every -IntervalMinutes and print only when something changed.
  Read-only; stop with Ctrl+C. Runs only while this PowerShell window is open; it is not a Windows service.
.PARAMETER Notify
  With -Watch: also show a Windows tray notification when new commits appear on GitHub.
#>
param([switch]$FastForward, [switch]$Watch, [switch]$Notify, [int]$IntervalMinutes = 10)
. "$PSScriptRoot\common.ps1"

function Show-Status($s) {
    $time = Get-Date -Format 'yyyy-MM-dd HH:mm'
    Write-Host "[$time] branch $($s.Branch)$(if (-not $s.OnMain) { ' (NOT main: switch to main)' }) | fetch $(if ($s.FetchOk) { 'ok' } else { 'FAILED (offline or not logged in)' })"
    Write-Host "  uncommitted files: $($s.Dirty.Count)"
    Write-Host "  vs origin/main: new on GitHub $($s.Behind), not pushed yet $($s.Ahead)"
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
        $key = "$($s.Branch)|$($s.Behind)|$($s.FetchOk)"
        if ($key -ne $last) {
            Show-Status $s
            if ($Notify -and $last -and $s.Behind -gt 0) { Show-Toast "main has $($s.Behind) new commit(s) on GitHub. Pull when your tree is clean." }
            $last = $key
        }
        Start-Sleep -Seconds ([Math]::Max(1, $IntervalMinutes) * 60)
    }
}

$s = Get-SyncStatus
Show-Status $s

if ($FastForward) {
    if (-not $s.OnMain) { Write-Host 'Not fast-forwarding: not on main.'; exit 1 }
    if ($s.TrackedDirty -gt 0) { Write-Host 'Not fast-forwarding: working tree has uncommitted changes.'; exit 1 }
    if ($s.Behind -eq 0) { Write-Host 'Already up to date.'; exit 0 }
    if ($s.Ahead -gt 0) { Write-Host 'You have unpushed commits and GitHub has new ones: use the MCP tool pull_latest_changes (it checks conflicts). Nothing changed.'; exit 1 }
    Invoke-RepoGit merge --ff-only origin/main | Out-Null
    if ($script:GitExit -ne 0) { Write-Host 'Fast-forward failed; nothing changed.'; exit 1 }
    Write-Host "Fast-forwarded main by $($s.Behind) commit(s)."
}
