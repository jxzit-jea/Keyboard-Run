# Codex — original graphical collection

Date: 2026-12-06. Contributor: Codex, existing Agent 1 workspace. Task #74; reservation #75. Initial delivery for the professional artwork request.

## Research and inventory
Read the shared design and development documents, existing asset registry and animal assets; inspected open Beast Evolution Studio and exported the actual BeginnerRing, Treadmill3 and WeightRack5 geometry read-only. Audited the existing Mouse, Wolf and Gorilla Blender sources. No animal source or Studio gameplay script changed in this task.

Visually inspected current public icons and thumbnails for 17 Roblox experiences; see [[Visual Market Research]] and its dated source JSON. Public metadata is a snapshot, not evidence that particular graphics caused performance. In-game UI for these references was not inspected. Third-party reference pictures remain in temporary research storage and are not redistributed in the project.

## Deliverables
- Four original experience icon concepts, 512 x 512 PNG with editable compositions.
- Six original 1920 x 1080 thumbnail scenes, each clean and promotional-text variants. Clean versions retain concept disclosures.
- Three provisional editable wordmarks, 1880 x 560 PNG.
- 63 original UI symbols; 158 normal, monochrome and primary-stat state exports at 128 x 128.
- Seven rarity families, each with badge, card, border, glow, unlock, reveal and indicator: 49 static layers.
- Nine reusable feature banners, clean/text variants: 18 exports at 1280 x 400.
- 244 final PNG/SVG pairs, ten rendered masters, packed editable Blender scene, generator scripts, manifest, validation report and 11 contact sheets.
- [[Graphical Style Guide]], [[Graphical Asset Inventory]], registry and branding links updated.

Entry point: `assets/branding/gallery.html`. Exact paths, dimensions and approval status: `assets/branding/manifest.json`. Rebuild instructions: `assets/source-files/README.md`.

## Tools and provenance
Blender 5.2.2 EEVEE, Python 3.14/Pillow, Node.js and resvg 2.6.2. Native project models and original SVG paths; no AI-generated replacement animals, purchased assets, paid generation credits or marketplace dependencies. Roblox public APIs and official Creator Hub documentation supplied dated research and export guidance. Stud shading was retained; images packed into the saved Blender scene. SVG backdrops are embedded for portability. Arial Black/Arial remain editable text; fonts are not redistributed. Tools currently target Windows font paths.

## Decisions and visual review
Navy/teal/gold connects the stud world, training and progression. Recommend icon B (Gorilla close-up) for owner review; stronger face recognition at 50 px than multi-animal compositions. Neutral rest-pose art preserves the supplied rigs; these are staged render studies, not gameplay captures. Concept skin colors and crests are proposals only.

Reviewed icons, thumbnail pairs, rarity cards, logos, banners, stat states and small-size contact sheets. Iteration preserved facial vertex colors on concept skins, increased dark outline symbol contrast, adjusted Mouse placement, shortened tournament banner type, and fitted contact-sheet labels. Training composition still has partial console occlusion and should receive a custom action-pose pass before marketing approval. Small composite icons require labels and preferably 48 px or larger. Rare layers are static templates, not animated VFX.

## Actual validation
`py assets/source-files/build_graphics.py` completed: 244 raster exports. One intermediate duplicate SVG stroke attribute error was corrected before the successful rebuild. `py assets/source-files/validate_exports.py`: all 244 PNGs decode, SVGs parse, dimensions match, UI/rarity transparency is present, no errors. Largest thumbnail 2,742,821 bytes, below the referenced 3 MB home-thumbnail limit. Visual checks at actual UI 32 px and experience-icon 50/96/150 px sheets. No physical mobile, live GUI or upload moderation test was performed. No Roblox asset IDs exist; manifest IDs are null. No experience publishing or asset uploads.

## Handoff and remaining work
Owner approval is needed for the provisional name/wordmark and marketing selection. Claude can edit vector paths/text and all ten Blender scenes. Before runtime integration, upload only approved assets under the correct owner, fill asset IDs, bind the state variants and verify scaling/contrast on devices. Develop actual skin/rebirth/Rampage systems before using concept depictions as gameplay claims. Improve action poses and training subject visibility for final promotional art. Do not describe this collection as a completed in-game UI integration.

## Git coordination
Worked on main under task #74 and reservation #75. Fetched origin/main: no incoming changes. Conflict check: none. Only the art collection and related documentation are selected for commit; unrelated `Untitled 1.md` is preserved. This report is included with the reviewed art commit; synchronization result is recorded in the final task handoff and assistant response.
