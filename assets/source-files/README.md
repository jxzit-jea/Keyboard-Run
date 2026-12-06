# Beast Evolution art sources

Original concept artwork using existing project animal meshes and measured Studio geometry. All brand choices require owner approval. No assets were uploaded.

`render_art.py` runs in Blender 5.2 from the repository root. `build_graphics.py` builds editable SVG and PNG graphics; PNG export uses `@resvg/resvg-js` through `rasterize.cjs`. Install the pinned dependencies listed in the scripts in a local tools folder, not the game runtime.

Animal sources remain in `assets/Animals/`. Concept skin material variants are art proposals only, not unlockable rewards. The JSON geometry snapshot is an export of the actual Beginner Ring, Fox Dash treadmill and Golden weight station. It is not a replacement for the Studio map.

## Rebuild

1. Install Blender 5.2, Python with Pillow, and Node.js.
2. Run `npm install --prefix assets/source-files` (resvg pinned to 2.6.2).
3. Run Blender in background with `--python assets/source-files/render_art.py`.
4. Run `py assets/source-files/build_graphics.py`.

The saved Blender scene packs its image textures. Rebuilding uses existing animal sources and the local stud texture when available. SVG compositions embed their rendered backdrops; text remains editable and uses Windows Arial Black/Arial. Fonts are not redistributed. PNG exports need no fonts. Original SVG sources are 64-unit UI grids exported at 128 px.

All renders are staged artwork, not gameplay screenshots. Concept crests and skin colors are proposals. Rare effects are static layers for later animation. No generation service, paid credit or marketplace asset was used.
