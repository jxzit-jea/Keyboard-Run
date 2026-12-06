# Training gym prototype — 2026-12-06

Implemented on the owner's explicit chat request to improve the pictured gyms and make training functional. This does not change the general environment approval gate or authorize production publishing.

## Project and vault findings

The repository retains the Keyboard Run name, while current design is Beast Evolution. Players are the animals (D-016). The open Studio place still has its old Rock Paper Scissors title. Its Map contains 15 tagged training machines and one CompanionZone; before this pass only the belts had motion. The opened project vault and Design/Animals and Training notes describe server-owned training and custom Motor6D animal rigs. Imported Pullup modules were left unused.

## Decisions

| Area | Prototype behavior |
| --- | --- |
| Start | E, controller X, or touch prompt at the TRAIN pad; choose an animal first |
| Stop | Q, controller B, or Stop training; grove ends when leaving its volume |
| Progression | Per-player, per-species attributes under Player.TrainingStats; session-only |
| Access | All five tiers available for testing; no purchases or unlock requirements yet |
| Rewards | Server ticks every two seconds; config controls rates, tier multipliers and stat cap |
| Stats | Treadmill adds Speed; weights and bars add Force/Health; grove adds Companionship |
| Persistence/combat | No saving layer exists; these stats are not yet wired into combat balance or animal movement speed |
| Animation | Existing animal walk clips on treadmills; original exercise poses, attached cosmetic dumbbells, bar grip alignment and calm grove motion |

## Changes

Dark gym floors, teal/coral accents, numbered lanes, physical headers, quieter tier highlights and visible interaction pads. `tools/ImproveTrainingGyms.luau` is an idempotent edit-time pass for the measured map. Source scripts live under `src/`; the same sources were applied to Studio. No changes to the imported Pullup modules or unrelated map districts.

The client only requests stop and renders server-owned state. Starts go through server ProximityPrompt handlers and TrainingService.Start. One session per player, one occupant per machine, with server proximity checks and cooldowns. Cleanup covers stopping, death, character replacement, disconnect and station removal. A single heartbeat drives reward ticks; no client elapsed time or stat values are accepted.

## Validation

- Rojo build succeeded; git diff whitespace check passed.
- Actual E prompt started Mouse treadmill training; Speed increased from 9 to 13 after four ticks. Q released the station and unanchored the character.
- Studio server-context smoke test passed all 15 stations: start, duplicate rejection, timed gain and release; distant activation rejected.
- Gorilla exercise joint transforms changed between samples.
- Final Gorilla pull-up grip alignment visually verified; final runtime output showed no training-script errors. Edit-time audit confirmed 44 new decor parts are anchored and non-colliding, with no temporary test scripts left in the edit DataModel.
- Studio place saved to Roblox as version 33, without publishing.
- Grove entry/gain/exit, Gorilla weight gains, no gains after stop and death cleanup passed in Studio.
- `tests/TrainingSmoke.server.luau` preserves the repeatable station test; it is not synced into the game.
- Still requires a two-client occupancy playtest, physical mobile/controller testing, final economy/persistence integration and art refinement for each species. These are not claimed as tested.

## Training feedback follow-up — Codex, task #72

The animal picker now shows replicated per-species session values and gains above base stats. The read-only `Shared.UI.AnimalStatsView` adapter falls back to roster defaults until attributes arrive, rebinds when folders are replaced, and returns a cleanup function. The training HUD shares this adapter and no longer polls stat text through the progress-bar signal. Opening the animal picker hides the training panel and unbinds its stop shortcut; closing restores it. Stopping training resets the progress attribute to zero.

Validation: seven adapter regression checks passed in Studio, picker text matched replicated Speed 10.5 during a real training session, and menu open/close hid/restored the HUD. The 15-machine regression suite was rerun. Final detailed results and synchronization are recorded in the timestamped Codex handover under Logs/Agent 1.

These improvements do not add saving, combat, unlocks or movement bonuses. Scene audit: 4,836 Workspace BaseParts in the sampled play session; zero MeshParts and zero Texture/Decal instances. Particle image assets are a separate category. No performance gain is claimed.

### References used

LihFolk Vault V2: Server Authority and Validation; Clickable and Interactive Parts - ClickDetector, ProximityPrompt and Touched; Events Signals and Connections; Procedural Animation; Animating Creatures and Monsters; Level Design Principles - Flow Sightlines and Landmarks.

Official references: [client/server security](https://create.roblox.com/docs/scripting/security/client-server-boundary), [Motor6D transforms](https://create.roblox.com/docs/reference/engine/classes/Motor6D/Transform).
