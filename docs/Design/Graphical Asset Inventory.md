# Graphical asset inventory — 2026-12-06

Audited by Codex for task #74. Existing original assets remain unchanged.

| Existing resource | Evidence / reuse decision |
| --- | --- |
| Mouse, Wolf, Gorilla | Three .blend source files open in Blender 5.2; mesh and armature objects, five action clips each. Used actual meshes for promotional renders. |
| Generated game models | Shared AnimalBuild + Data/Clips use studded colored Parts. Visual proportions and palette preserved; no model replacement. |
| Square stud appearance | Existing Blender material references the local stud-voxel texture. Reused in renders; no new stud geometry added to animal meshes. Original sources not overwritten. |
| Map geometry | Read-only Studio snapshot of BeginnerRing, Treadmill3 and WeightRack5; geometry JSON retained for reproducible staging. No live map changes in this task. |
| UI | Code-built AnimalPicker and TrainingHUD, no existing custom uploaded symbol registry. New image files remain separate until upload approval. |
| Skins/accessories | No implemented skin ownership/switching pipeline found. Crystal, gold and volcanic render treatments are marked concept-only. No prices, rarity entitlement or stat boosts assigned. |
| Daily wheel/Rampage/rebirth | World landmarks and design notes exist; corresponding gameplay services absent from inspected source. Banners are concepts/templates. |
| Existing references | User gym screenshot and actual Studio captures from previous tasks; current external references used only for research. |
| Tool availability | Blender 5.2, Python/Pillow, Node, resvg 2.6.2, Studio MCP, public web tools and authenticated project CLI verified. No Meshy/Blender MCP required. No paid generation used. |

The full new asset inventory is `assets/branding/manifest.json` and CSV: each row records source/export path, dimensions, creation method, purpose/system, approval status, byte size, null Roblox asset ID and actual in-game-test status. There are no invented asset IDs.

## Integration handoff

Use `assets/ui-icons/<name>__normal.png` for ImageLabels/ImageButtons and the corresponding `__mono.png` for tintable outlines. Priorities: speed/force/health/companionship in AnimalPicker and TrainingHUD, animals for OpenAnimals, then implemented navigation only. Requested symbols for unimplemented systems are future-use art, not evidence of functioning features.

After authorized upload, record real image IDs in a shared registry and bind ImageLabel.Image to those IDs; leave callbacks and server logic intact. Suggested visible size is 24–32 px with 44 px or larger touch hit area. This task does not upload, inject placeholders, or replace the UI architecture.

## Source / export layout

- `assets/source-files/`: Blender render script, measured Studio geometry, multi-scene .blend, deterministic SVG generator and PNG rasterizer.
- `assets/renders/`: 1024 square and 1920×1080 master scene renders.
- `assets/game-icons/`: four 512 square concepts and editable compositing SVGs.
- `assets/thumbnails/`: six compositions, each with/without promotional headline.
- `assets/branding/`: three editable provisional wordmarks, manifests and QA/contact sheets.
- `assets/ui-icons/`: coherent original symbols and state examples, SVG + transparent PNG.
- `assets/rarity/`: seven rarity families, badges and card treatments.
- `assets/banners/`: nine feature/event templates, with/without promotional text.

Do not commit external reference images, Blender backup files or machine-specific raster job lists. Rebuild exports from source and inspect contact sheets before replacing approved assets.
