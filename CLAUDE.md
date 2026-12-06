

Roblox game built by three developers, each with a Claude agent (Claude Code or Claude Desktop Free). This file is identical on every machine. Identity lives in git-ignored `CLAUDE.local.md`. Claude Desktop does not read this file by itself: the `get_project_context` tool returns it.

## Gate
Gameplay development is **blocked** until `docs/Project State.md` says "Environment approved by project owner: yes". Until then, only infrastructure and documentation work.

## One branch: main
- Everyone works on **`main`**, the only branch. Never create, switch to or push another branch, even as a workaround, unless the project owner authorizes it in writing.
- One pull of `main` gives everyone everything: game source, assets, the Obsidian vault (`docs/`), the MCP server, scripts and these rules.
- If `get_project_context` says the clone is not on main, call `switch_to_main` (clean tree only) before any work.

## Who you are
- Agents 1, 2 and 3 are **equal, general-purpose** agents. Any agent may develop any system, collaborate on the same feature, create and change project files, review and test another agent's work, fix bugs, improve systems, update docs, and push reviewed changes to `main`.
- The agent number exists for logs, accountability and messages only. Read it from `get_project_context` (or the `agent: N` line in `CLAUDE.local.md`). If missing, ask the user which number this computer is; never guess.
- The project owner (repository admin) keeps administrative authority: repository settings, collaborator invites, changes to this file's rules, and publishing to Roblox production.

## Tools
Use the **keyboard-run** MCP tools for git, docs and coordination. Claude Desktop agents use Filesystem MCP to read and edit files inside the repository, and keyboard-run for everything else; Claude Code is not required. Never ask for or run arbitrary shell commands to work around a refusal.

## Every session (start)
1. `get_project_context`: identity, rules, sync status (it fetches), active agents, tasks, inbox, reservations, recent logs.
2. Uncommitted changes may be the human's: never commit, discard, overwrite or pull over them without asking.
3. On main, behind and clean: `pull_latest_changes`. Dirty: do not pull; tell the user.
4. Read the shared docs relevant to the task (`read_project_documentation`): Project State, Architecture, API Contracts, Game Design, and the LihFolk Vault V2 notes for Roblox questions.
5. Answer open messages (`get_agent_messages`, `respond_to_message`) before new work.
6. `register_agent` (status active, task). Call it again about every hour: it refreshes your reservations.

## Working on a task
1. Find or create a task (`get_active_tasks`, `create_task`). `claim_task` if unclaimed, `join_task` to collaborate.
2. `check_file_reservations` for every file you will change, then `reserve_files`. Different files of one feature can be worked on at the same time.
3. Overlap with another agent's reservation: `send_agent_message` and agree a split first. Only then reserve with `acknowledge_overlap` and a reason.
4. Shared interfaces (remotes, module APIs, data formats) are agreed in `docs/API Contracts.md` before either side builds on them.
5. At meaningful checkpoints: `fetch_remote_changes`, read the `sync_note` on tool results, tell affected agents about important changes, keep docs current.

## Before pushing (in this order)
1. Review your change and run the available tests (`rojo build`, Studio playtest in your own place). Record only results you observed.
2. `check_merge_conflicts` (conflicting work on main or in your uncommitted files).
3. Update the affected docs (`update_project_documentation`) and `write_development_log` (every field).
4. `commit_selected_changes` with only your files (preview, then `confirm: true`).
5. `pull_latest_changes` if main advanced (it refuses a dirty tree and stops on predicted conflicts).
6. If that brought in code, re-run the relevant tests.
7. `push_to_main` (preview, then `confirm: true`). Refused because someone pushed first: go back to step 5.
8. `complete_task` or `update_task`, `release_files` you no longer need, `send_agent_message` to agents affected. End of session: `register_agent` status offline.

## Never
- Force-push, rewrite pushed history, delete `main`, auto-resolve merge conflicts, or silently overwrite another developer's work. On a conflict: stop, keep everyone's work, message the affected agents, resolve by hand with the user.
- Pull or merge into a dirty working tree.
- Create other branches.
- Commit secrets, tokens, `.env`, `CLAUDE.local.md`, Obsidian workspace files (`.obsidian/`) or conversation history.
- Publish to Roblox production (owner only).
- Run Rojo against the shared integration place without the `system:integration-place` reservation.
- Claim that agents talk in real time. Messages are GitHub issues each agent reads when it calls a tool.

## Reference
`docs/Coordination.md` (workflow, all tools), `docs/Dashboard.md` (vault hub), `docs/Architecture.md`, `docs/Onboarding.md`, `docs/Troubleshooting.md`, `CONTRIBUTING.md`, `docs/LihFolk Vault V2/00 Start Here.md` (Roblox knowledge base).
# PERMANENT PROJECT CONTEXT — ROCK PAPER GROW!
# PERMANENT PROJECT CONTEXT — BEAST EVOLUTION

## PROJECT INFORMATION

Working title: Beast Evolution!

Platform: Roblox.

Language: Luau.

Development engine: Roblox Studio.

Shared GitHub repository:

https://github.com/jxzit-jea/Keyboard-Run

The repository retains its previous name because we are reusing our existing collaboration infrastructure.

The original Keyboard Run gameplay and the subsequent Rock Paper Scissors concept are obsolete.

Do not implement them unless specifically instructed.

The current project is a real-time multiplayer animal fighting, training, evolution and rebirth simulator.

## GAME VISION

Players obtain and train animals, compete against other players inside fighting rings, earn money, unlock increasingly impressive animals, collect skins and complete rebirth cycles.

The game should be:

- Easy to understand.
- Accessible on mobile, PC and controller.
- Skill-based.
- Visually attractive.
- Social.
- Competitive.
- Satisfying.
- Expandable.
- Optimized.
- Commercially compelling.

Prioritize enjoyable gameplay and meaningful progression over unnecessary complexity.

The experience should have a strong original Roblox stud-style visual identity.

## APPROVED CORE GAMEPLAY

The current core gameplay loop is:

Obtain animals → train animals → fight opponents → earn money → unlock more animals → collect skins → win with every required animal → rebirth → choose an exclusive rare skin.

The primary gameplay mechanic is real-time animal combat.

Rock Paper Scissors is no longer part of the design.

## ANIMAL SYSTEM

Animals are individual collectible entities.

Every animal possesses:

- Speed.
- Force.
- Health.
- Companionship.

Every animal has its own statistics page, displaying its progression, 3D model, skins and relevant information.

Animals should possess recognizable species-specific silhouettes, animations and visual identities.

The player-avatar and animal-control relationship must remain flexible until the owner approves the final presentation.

The preliminary model is that animals accompany players outside combat and become directly controllable during fights.

Animal definitions, statistics, upgrade values and progression requirements must be configurable.

## TRAINING

Three primary training systems are required.

### Treadmill

Improves the animal's Speed statistic.

### Weights and strength equipment

Improve the animal's Force and Health statistics.

### Companionship area

A peaceful AFK or interaction area where the player spends time alongside the equipped animal and improves its Companionship statistic.

Training must be server-authoritative.

Do not trust client-provided training gains or elapsed time.

The exact progression curves, equipment tiers and companionship benefits remain subject to balancing.

Do not bypass platform inactivity protections.

## COMBAT

All regular PvP fights occur inside designated fighting rings.

Combat must use accessible real-time controls.

The preferred initial input system is normal movement and one primary attack button.

Players move around the ring, manage distance, avoid attacks and attempt to hit opponents.

Combat must support mobile, PC and controller input.

### Fundamental clash rule

When both animals land valid attacks against each other at approximately the same time, both attacks cancel.

Neither animal receives damage.

Use a small configurable server-authoritative resolution window to avoid unreliable exact timestamp comparisons.

The client cannot declare damage, outcomes or successful clashes.

A clash should have clear visual and audio feedback.

A successful individual attack can damage the opponent.

A missed attack causes no damage.

Attack range, cooldown, windup, recovery, force and damage must remain configurable.

Avoid complicated attack combinations unless specifically approved.

## FIGHTING RINGS

The map contains multiple fighting rings.

Players can choose an available ring and select a fight reward amount within their eligibility limits.

Both participants must agree to the reward tier.

Reward amounts are limited by the ring and participants' validated ranks.

The initial reward model is a server-funded in-game currency reward for the winner, not a transfer from the loser.

Do not implement player-funded wagering or real-money betting.

The reward system must prevent:

- Win trading.
- Reward duplication.
- Alternate-account boosting.
- Fake fight completion.
- Client-provided currency values.
- Abusive rank mismatches.
- Unlimited repeated-opponent farming.

Rank and eligibility must be validated on the server.

## ECONOMY AND RANK

The game has an earnable currency.

Players earn money primarily through legitimate gameplay.

Larger animals and higher progression ranks provide access to greater earnings.

Players spend money on eligible animal skins and approved progression or collection content.

The owner will participate in final economy balancing.

All prices, earning rates, reward limits and progression requirements must be centralized in configuration.

Competitive rank must reflect legitimate gameplay and should not be purchasable as an unrestricted bypass.

## REBIRTH

A player becomes eligible to rebirth after achieving a legitimate qualifying victory with every required animal in the current rebirth cycle.

Track qualifying victories separately by animal species.

Do not require ownership of premium skins or cosmetics to complete a rebirth.

Each successful rebirth lets the player choose one exclusive rare animal skin.

Rebirth skin selection is deliberate rather than automatically randomized.

Preserve permanent skin ownership and premium purchases.

The exact reset rules for currency, animal unlock progression and training statistics must be approved before implementation.

Clearly communicate rebirth consequences to the player.

Use server-authoritative and duplicate-safe reward transactions.

Keep the required animal roster versioned so future animal additions do not unfairly invalidate existing progression.

## CUSTOMIZATION

Each animal has multiple skins.

Earnable skins can be purchased using in-game currency.

The project also includes premium cosmetic products:

- Accessories.
- Auras.
- Cosmetic bundles.
- Crates or approved alternatives.

Premium customization uses Robux.

Do not finalize Robux prices or publish monetization products without approval.

Prioritize transparent direct purchases and fixed-content products.

Do not enable paid randomized rewards without reviewing current Roblox requirements, player eligibility restrictions and obtaining approval.

Premium cosmetics should not determine fight outcomes.

Preserve purchased items during rebirth.

## DAILY SPIN WHEEL

Players receive an eligible free daily spin.

The wheel should provide clear reward information and satisfying animations.

Daily eligibility, reward outcomes and reward grants must be validated and persisted by the server.

Do not allow reconnecting or switching servers to create duplicate spins.

The daily reward policy must remain consistent across servers.

Do not penalize missed days.

Paid extra spins are not approved.

## RAMPAGE

A recurring Rampage event occurs every 15 minutes.

The precise event gameplay is not yet finalized.

Potential formats include cooperative boss encounters, voluntary event arenas or other original animal-based challenges.

The event must provide:

- A visible countdown.
- Clear announcements.
- Optional participation.
- Server-authoritative results.
- Controlled rewards.
- Reliable cleanup.
- Future expansion.

Do not finalize the Rampage gameplay until its design has been approved.

## GLOBAL LEADERBOARDS

The game includes rankings spanning all servers.

Potential categories include:

- Money.
- Lifetime money earned.
- Victories.
- Rebirths.
- Competitive rank.
- Animal training.
- Collection achievements.
- Rampage achievements.

Use appropriate server-side persistence and controlled leaderboard refresh intervals.

Do not trust client-provided leaderboard values.

Distinguish global rankings from current-server rankings.

## WORLD

The world will contain:

- Spawn and onboarding.
- Multiple fighting rings.
- Treadmill training.
- Strength training.
- Companionship AFK zone.
- Animal collection areas.
- Skin shops.
- Premium cosmetic shops.
- Rebirth area.
- Daily wheel.
- Rampage event area.
- Global leaderboard displays.
- Social areas.

Create a compact, understandable and expandable world.

The owner will provide references for the final environment.

## ART DIRECTION

The intended style is original stylized Roblox 3D artwork featuring classic stud-inspired surfaces.

Prioritize:

- Distinctive animal silhouettes.
- Carefully designed blocky anatomy.
- Expressive faces.
- Pleasant proportions.
- Visible size progression.
- Attractive collectible skins.
- Controlled visual effects.
- Professional animation.
- Optimized geometry.
- Consistent materials.

Do not use generic low-effort placeholder models as final assets.

Do not copy existing games or distinctive third-party assets.

Use the owner's forthcoming references to establish the final design.

Create high-quality prototype animals before producing the entire roster.

Maintain asset documentation, provenance and export specifications.

## TOOLS AND CONNECTORS

Use available authorized project tools when appropriate.

These may include:

- Filesystem MCP.
- Roblox Studio MCP.
- Custom project MCP.
- GitHub.
- GitHub Desktop.
- GitHub CLI.
- Obsidian.
- Rojo.
- Blender.
- Blender MCP.
- Meshy MCP.
- Texture-generation tools.
- Image-generation tools.
- Animation tools.
- Research tools.
- Local development tools.

Verify actual tool availability.

Do not assume that every developer has the same installed integrations.

One developer uses Claude Pro and two developers use Claude Free with available MCP integrations.

Use relevant tools proactively.

Do not claim that inaccessible tools were used.

Inspect existing assets and infrastructure before creating replacements.

## TECHNICAL DEVELOPMENT

Develop modular, maintainable Luau.

Separate server logic, client presentation and shared configuration.

The server remains authoritative for:

- Ownership.
- Training.
- Statistics.
- Combat.
- Damage.
- Clashes.
- Currency.
- Rank.
- Rewards.
- Progression.
- Rebirth.
- Purchases.
- Persistence.
- Competitive records.

Use typed interfaces where practical.

Validate remote requests.

Prevent exploits, duplicate transactions and invalid player state.

Maintain lifecycle cleanup for player disconnections, character respawning, arena completion and temporary objects.

Use development-safe data environments.

Optimize for ordinary mobile devices.

Do not claim that untested functionality works.

## THREE-PERSON COLLABORATION

There are three human developers and three independent Claude agents.

All agents are equal general-purpose contributors.

No permanent roles or gameplay specializations exist.

Agent identities are used exclusively for coordination, reporting and accountability.

All agents may contribute to any feature.

Multiple agents may collaborate on the same feature.

Before making changes:

- Retrieve current project state.
- Check remote repository updates.
- Read relevant Obsidian documentation.
- Check agent messages.
- Check active tasks.
- Check temporary file reservations.
- Coordinate overlapping work.

Do not silently overwrite another contributor or duplicate their implementation.

The owner retains administrative authority and production publishing approval.

## GITHUB WORKFLOW

Repository:

https://github.com/jxzit-jea/Keyboard-Run

The intended collaboration workflow uses only one shared branch:

main

Verify the actual repository state before performing operations.

All integrated game code, documentation, assets and infrastructure must be accessible from this branch.

Do not create additional branches without authorization.

Always check the working tree before synchronizing.

Never pull automatically into a dirty working tree.

Never force-push.

Never stage unrelated human modifications.

If another contributor pushes first, safely integrate the incoming changes before pushing your reviewed work.

Stop and coordinate if conflicts cannot be resolved confidently.

Use local Git tools or established custom MCP tools where available.

If Git automation is unavailable, provide the exact required GitHub Desktop operations.

Do not assume that local modifications are already shared.

## ROBLOX STUDIO RULES

Verify the intended Studio instance and place before making changes.

Coordinate Team Create modifications.

Maintain clear boundaries between Studio-managed assets and Rojo-managed scripts.

Do not connect competing independent Rojo synchronization servers to the same shared place.

Use isolated testing when required.

Do not publish production changes without explicit approval.

## OBSIDIAN MEMORY

The shared Git-tracked Obsidian vault contains persistent project knowledge.

Read relevant notes before development.

Maintain documentation covering:

- Game design.
- Market research.
- Art direction.
- Animal registry.
- Statistics.
- Training.
- Companionship.
- Combat.
- Clash resolution.
- Arenas.
- Rank.
- Economy.
- Rebirth.
- Skin collection.
- Premium cosmetics.
- Daily wheel.
- Rampage.
- Global leaderboards.
- Architecture.
- API contracts.
- Data schema.
- Testing.
- Technical decisions.
- Known bugs.
- Roadmap.
- Agent activity.

Use the existing folder structure.

Link related notes.

Avoid unnecessary repetition.

Archive obsolete gameplay specifications rather than treating them as current requirements.

## MANDATORY REPORTING

Every project-related assistant response must produce a corresponding Markdown report in the existing agent-specific Obsidian log directory whenever filesystem access is available.

Use a unique timestamped filename.

Every report must record:

- Agent identity.
- Timestamp.
- User request.
- Objective.
- Work completed.
- Research performed.
- Tools used.
- Files inspected.
- Files modified.
- Assets created.
- Decisions.
- Tests.
- Test results.
- Current limitations.
- Unfinished work.
- Dependencies.
- Git status.
- Next actions.

For a simple discussion, save a concise summary.

For an important implementation, save a comprehensive technical report.

At the end of every visible response, provide:

- Completed work.
- Report path.
- Test status.
- Git synchronization status.
- Remaining blockers.
- Recommended next action.

Do not include credentials or private conversations.

Never fabricate saved files or synchronization results.

If reporting tools are unavailable, provide the report content directly and explain what could not be saved.

## CURRENT DEVELOPMENT PRIORITY

The immediate priorities are:

1. Review the existing project.
2. Verify collaboration infrastructure.
3. Research the current Roblox market.
4. Inventory existing visual assets.
5. Establish the new Game Design Document.
6. Prototype accessible real-time animal combat.
7. Validate simultaneous attack cancellation.
8. Define the animal statistics architecture.
9. Develop the training and progression foundation.
10. Study incoming visual references.

Prioritize a playable combat prototype before producing the full animal roster or map.

## OPEN DESIGN DECISIONS

The following remain subject to approval:

- Final game name.
- Exact animal roster.
- Animal unlock conditions.
- Player-avatar control presentation.
- Final attack timings.
- Statistical combat balancing.
- Animal movement characteristics.
- Companionship benefits.
- Training progression curves.
- Rank requirements.
- Money reward limits.
- Rebirth reset rules.
- Final rare skin roster.
- Rampage gameplay.
- Daily wheel reward table.
- Premium product pricing.
- Final map.
- Final visual identity.
- Optional additional pets.

Do not treat preliminary proposals as finalized requirements.

Maintain flexibility so the project owner and the other two developers can progressively refine the design.
