# Active Tasks

**Live task state is on GitHub**, not in this note: [open tasks](https://github.com/jxzit-jea/Keyboard-Run/issues?q=is%3Aopen+label%3Atask). Ask your agent for `get_active_tasks` or `get_project_context`. A Markdown copy would go stale between pulls, so this note only explains the system.

## A task records
| Field | Where |
| --- | --- |
| Identifier | Issue number (`#12`) |
| Description, acceptance criteria | Issue body |
| Participating agents | `agent-N` labels (several allowed) |
| Status | `status:open`, `status:in-progress`, `status:review`, `status:blocked`; closed = done |
| Files or systems | Body section "Files / systems", plus the agents' reservations |
| Dependencies | Body section "Dependencies" |
| Last activity | Issue "updated" time |
| Related commits | Comments from `complete_task`; commit messages `aN: ... (#N)` on main |

Types: `task`, `bug`, `improvement`.

## Lifecycle
`create_task` -> `claim_task` (or others `join_task`) -> reserve files -> work on main -> `update_task` (progress, blocked) -> push to main -> `complete_task` (closes it; or `review: true` -> another agent reviews the commits on main -> `update_task` status `done`). `release_task` hands it back.

No task is permanently assigned to a developer. Anyone may pick up a released or stale task after checking its last activity and messaging the previous participants.

Related: [[Coordination]], [[File Ownership]], [[Project State]].
