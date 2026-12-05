# Claude Code SessionStart hook. Stdout becomes session context. Read-only: fetch only, never merges.
# Always exits 0 so a network problem never blocks a session.
try {
    . "$PSScriptRoot\..\common.ps1"
    $agent = Get-AgentId
    $s = Get-SyncStatus
    $lines = @('=== Keyboard Run session sync report ===')
    if ($agent) { $lines += "Agent identity: Agent $agent (from CLAUDE.local.md)" }
    else { $lines += 'Agent identity: NOT SET. Ask the user which agent (1, 2 or 3) this is and have them run tools/Setup-Developer.ps1. Do not edit files until it is set.' }
    $lines += "Branch: $($s.Branch)"
    if ($s.Branch -in 'main', 'develop') { $lines += "WARNING: on '$($s.Branch)'. Create a feature branch before editing." }
    $lines += "Uncommitted files: $($s.Dirty.Count)" + $(if ($s.Dirty.Count) { ' (may belong to the human; do not commit, stash or discard without asking)' } else { '' })
    $lines += 'Fetch: ' + $(if ($s.FetchOk) { 'ok' } else { 'FAILED (offline or git not logged in); remote state may be stale' })
    if ($s.Upstream) { $lines += "Upstream $($s.Upstream): ahead $($s.Ahead), behind $($s.Behind)" }
    if ($null -ne $s.BehindDevelop) { $lines += "origin/develop commits not in this branch: $($s.BehindDevelop)" }
    if ($s.Behind -gt 0) {
        $lines += $(if ($s.Dirty.Count) { 'Behind upstream with a dirty tree: do NOT merge. Tell the user.' } else { 'Behind upstream, tree clean: safe to run tools/Get-RemoteStatus.ps1 -FastForward.' })
    }
    if ($agent) {
        $msgs = @(Get-OpenMessages $agent)
        $lines += "Inbox docs/Messages/Agent ${agent}: $($msgs.Count) open"
        foreach ($m in $msgs) { $lines += "  [$($m.Priority)] $($m.File) from $($m.From)" }
        $issues = Get-AgentIssues $agent
        if ($null -eq $issues) { $lines += 'GitHub issues: unavailable (gh missing or not logged in)' }
        else {
            $issues = @($issues)
            $lines += "GitHub issues labelled agent-${agent}: $($issues.Count) open"
            foreach ($i in $issues) { $lines += "  #$($i.number) $($i.title)" }
        }
    }
    $lines += 'Next: read docs/Project State.md and docs/Active Tasks.md, handle open messages, check docs/File Ownership.md before editing.'
    $lines -join "`n" | Write-Output
} catch {
    Write-Output "Keyboard Run sync report failed: $($_.Exception.Message). Run tools/Get-RemoteStatus.ps1 by hand."
}
exit 0
