# Claude Code SessionStart hook. Stdout becomes session context. Read-only: fetches, never merges.
# Uses the Keyboard Run MCP CLI (GitHub tasks, inbox, reservations); falls back to a git-only report.
# Always exits 0 so a network problem never blocks a session.
try {
    . "$PSScriptRoot\..\common.ps1"
    $report = Invoke-KrCli @('report')
    if ($report) { Write-Output $report; exit 0 }

    $agent = Get-AgentId
    $s = Get-SyncStatus
    $lines = @('=== Keyboard Run session report (git only: Node or tools/kr-mcp/node_modules missing, run tools/Setup-Developer.ps1) ===')
    $lines += if ($agent) { "Agent: Agent $agent" } else { 'Agent: NOT SET. Ask the user which agent number this computer is (1, 2 or 3) and have them run tools/Setup-Developer.ps1.' }
    $lines += "Branch: $($s.Branch)"
    $lines += "Uncommitted files: $($s.Dirty.Count)" + $(if ($s.Dirty.Count) { ' (may be the human''s: do not commit or discard without asking)' } else { '' })
    $lines += 'Fetch: ' + $(if ($s.FetchOk) { 'ok' } else { 'FAILED (offline or not logged in)' })
    if ($s.Upstream) { $lines += "Upstream $($s.Upstream): ahead $($s.Ahead), behind $($s.Behind)" }
    if ($null -ne $s.BehindDevelop) { $lines += "origin/develop commits not in this branch: $($s.BehindDevelop)" }
    $lines += 'Tasks, inbox and reservations unavailable here: check GitHub issues (labels task, message, reservation).'
    $lines -join "`n" | Write-Output
} catch {
    Write-Output "Keyboard Run session report failed: $($_.Exception.Message). Run tools/Get-RemoteStatus.ps1 by hand."
}
exit 0
