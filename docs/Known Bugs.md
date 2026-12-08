# Known Bugs

Every bug is a GitHub issue with the `bug` label and the `agent-N` label of whoever works on it (anyone may). This note lists only bugs that block others or need context beyond the issue. Each agent edits only its own rows.

| Issue | Area | Working on it | Blocks | Summary | Status |
| --- | --- | --- | --- | --- | --- |
| - | Studio integration place | Agent 1 | - | `Client/UI/UltimateHUD` and `Shared/Config/Ultimate` exist only in Studio (not in git, not required by any script). Someone's work in progress: commit it to the repo or the next Studio sync will not know about it. Left untouched on 2026-12-08. | open |
| - | Combat audio | Agent 1 | - | Swing, hit, clash, countdown, victory, defeat sounds have no licensed id yet (`Shared.Config.Sfx`, empty slots play nothing). Needs Roblox-licensed audio or owner-approved uploads. | open |
| - | Combat v1 | Agent 1 | - | In a driven bot fight, after 3 landed hits several swings at very close range missed. Could be bot dodging (Beginner profile) or the cone check when bodies overlap; not isolated yet. | investigate |
| - | Combat v1 | Agent 1 | - | Local dash moved 18.1 studs for a configured 16.3 (about 10 % overshoot, within the server movement budget). | tune |

Related: [[Testing]], [[Active Tasks]].
