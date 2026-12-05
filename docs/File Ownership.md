# File Ownership

There are **no permanent owners** of game systems. Any agent may change any file, under **temporary ownership**: an advisory reservation tied to a task. Details and limits: [[Coordination]].

## Rules
1. Before modifying existing files: `check_file_reservations` for them.
2. Free: `reserve_files` (task, paths, optional TTL). Use folders for a whole system, `system:<name>` for things that are not files.
3. Reserved by another agent: message them (`send_agent_message`) and agree who changes what. Only after agreeing, reserve with `acknowledge_overlap: true` and a `reason`.
4. Different files of the same feature can be reserved by different agents at the same time.
5. Keep reservations alive with `register_agent` (heartbeat); release them with `release_files`, `complete_task` or `release_task`.
6. Expired reservations (no heartbeat within the TTL) no longer block anyone, but check the holder's latest log and message them before taking over.
7. Never silently overwrite another developer's changes. Conflicts are resolved by hand with the other author.

Reservation fields (stored in the GitHub issue): agent, task, files or systems, created, last heartbeat, TTL; closed issue = released.

## Common system names
| Name | Meaning |
| --- | --- |
| `system:integration-place` | Running Rojo against the shared integration place |
| `system:release` | Preparing a release (owner) |
| `system:datastore-schema` | Changing saved player data format |

## Stewardship that does remain
| Area | Who | Why |
| --- | --- | --- |
| Roblox production publishing, repository settings, collaborator invites, authorizing any branch other than `main` | Project owner | Administrative and production authority |
| Shared rules (`CLAUDE.md`, `.claude/`, safety checks in `tools/`) | Any agent may propose (message the owner); the owner approves before the change is pushed | Same rules on every machine |

Related: [[Active Tasks]], [[API Contracts]].
