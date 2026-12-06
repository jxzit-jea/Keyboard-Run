# Beast Evolution — graphical style guide v1

Status: **provisional art direction**, 2026-12-06, Codex task #74. Name, logos, skins and marketing artwork require owner approval. See [[Visual Market Research]] and [[Graphical Asset Inventory]].

## Identity and composition

Actual project animals first: warm-gray Mouse with pink ears and long tail; gray/cream Wolf; heavy gray Gorilla with broad muzzle. Preserve their stepped box construction, square stud texture, bone proportions and face shapes. Promotional rare materials are explicitly concepts on these rigs. Do not imply they are obtainable skins.

One subject or interaction per composition. Icon subjects use most of the square; prioritize faces and silhouette over text. Wide formats reserve the upper-left band for an editable headline. Keep feet grounded, avoid eye-level tangencies with equipment, and keep effects behind or between subjects. Original exported ring/gym geometry establishes authenticity; staged compositions are not gameplay captures.

## Color tokens

| Token | Hex | Use |
| --- | --- | --- |
| Ink | #14273E | Outlines, plates, backdrop |
| Paper | #F4F8FF | Text and upper-left highlights |
| Training teal | #43D6C3 | Speed, interaction, training accents |
| Reward amber | #FFC65A | Reward concepts and brand emphasis |
| Impact coral | #FF856B | Combat/event accents |
| Collection violet | #B798FF | Skins and collection |
| Navigation blue | #A9D8ED | Neutral controls |

Use one category accent plus ink and paper per UI symbol. Normal state includes a restrained upper-left highlight. Do not combine all category accents in one symbol or introduce arbitrary rainbow gradients.

## Typography, lines and materials

Editable SVG wordmarks and headline text use **Arial Black** with Arial/sans-serif fallback; these are locally installed fonts, not bundled font files. Keep text editable while the title is provisional. Roblox UI should retain its existing FredokaOne/approved font until a separate typography pass is authorized. Never treat promotional lettering as a font requirement for all game text.

Icon design grid: 64×64, approximately 6 px safe margin, 3.3 px navy outline, round joins, consistent broad silhouettes. Exports: 128×128 RGBA. At 32 px, remove unnecessary detail in future revisions before increasing glow. Monochrome alternatives use paper outlines on transparent backgrounds.

3D: warm key upper-left/front, cool fill right, teal rim behind. Soft broad highlights and contact shadows; no mirror-polished ordinary fur. Studs remain visible on larger forms. Gold/crystal/volcanic art concepts use different material response plus original crest accents, not a hidden gameplay advantage.

## States and accessibility

Four stat icons include normal, monochrome, selected, hovered, pressed, disabled, locked, unlocked, active and inactive samples. Selected/active adds a bordered backing; pressed shifts/insets the symbol; disabled/inactive desaturates; locked/unlocked uses a distinct lock overlay. Other symbols ship normal and monochrome; state treatments can be composed at runtime to avoid redundant texture memory.

Do not rely on color alone: use text labels with icons; rarity combines color, polygon silhouette, Roman numeral and full rarity name. Keep actionable labels explicit. Controls should maintain at least 44 px input targets regardless of their smaller visible icon. Do not promise physical mobile accessibility without device testing.

## Rarity proposal

| Rarity | Color | Symbol treatment |
| --- | --- | --- |
| Common | #B7C6D5 | Four-sided seal / I |
| Uncommon | #7DDDAC | Five-sided seal / II |
| Rare | #61BCFF | Six-sided seal / III |
| Epic | #BB91FF | Seven-sided seal / IV |
| Legendary | #FFC65A | Eight-sided seal / V |
| Mythical | #FF856B | Ten-sided seal / VI |
| Rebirth exclusive | #43D6C3 | Twelve-sided seal / VII |

Each includes badge, item card, border, glow, unlock, reveal and collection-indicator graphics. These are static presentation assets, not implemented animations or rarity assignments. Glow is restrained concentric linework; use it behind content. Future particles should use a small number of outward sparks, no full-screen flash or uncontrolled bloom; respect reduced-effects settings.

## Marketing truthfulness and approval

All art is awaiting approval. Combat, evolution sequence, rebirth, rare skin, Rampage and collection concept scenes carry a visible disclosure even in their no-promotional-text exports. Training is an implemented prototype, still labeled as development artwork. Seasonal/tournament banners are templates, not event announcements. Do not install a provisional wordmark into the live game or upload marketing imagery until the owner approves the representation.

## Measured review limits

The 32 px contact sheet is a stress check. Primary stats and navigation read at 32 px. Composite training/reward symbols, crate interior lines and rarity details should render at 48 px or larger with a text label. Category-colored open strokes keep search, back, challenge and rebirth visible on navy. This is desktop raster inspection, not device or live UI validation.
