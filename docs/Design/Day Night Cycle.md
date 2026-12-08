# Day Night Cycle

Status: **implemented, values proposed** (Agent 1, 2026-12-08, #86). Config: `src/shared/Config/DayNight.luau`. Runtime: `src/client/Effects/DayNight.client.luau`.

Related: [[Graphical Style Guide]], [[VFX]], [[UI Design System]], [[Combat Formulas]].

## How it works
- One full cycle = `CycleSeconds` (1200 s = 20 min). Daylight (06:00 to 18:30) takes `DayShare` 70 % of it, night the other 30 %, so days are longer than nights.
- The clock is a pure function of `workspace:GetServerTimeNow()`: every client computes the same time with no remote, a player who joins sees the current phase at once, and fights or respawns never reset it. `workspace` attribute `DayNightOffset` (seconds, server-set) shifts it for tests or events.
- The client samples a keyframe table (`DayNight.Keys`) with smoothstep easing 10 times per second and sets `Lighting` (ClockTime, Brightness, Ambient, OutdoorAmbient, ExposureCompensation), `Atmosphere`, `ColorCorrection`, `Bloom` and `SunRays`. Midday (12:30) is the authored look of the place.
- Phases shown on the HUD: Sunrise, Morning, Midday, Afternoon, Sunset, Dusk, Night (`DayNight.Phases`). The HUD pill under the Rampage chip shows phase and time, sun-yellow by day, moon-blue at night (`Lighting` attributes `Clock` and `Night`, written locally).

## Night lighting (Studio-managed map, added 2026-12-08)
| Tag / object | Behaviour | Count |
|---|---|---|
| `NightLight` (CollectionService) on Light instances | Off by day, fade in with night; authored Brightness or attribute `NightBrightness` = night maximum | 58 |
| Street lamps (`Map/**/Lamp/Bulb`) | PointLight tagged `NightLight` (Range >= 22), bulb part tagged `NightGlow` | 20 |
| `NightGlow` on parts | Switch to Neon at night, back to the authored material by day | 20 |
| `NightFlood` part in each ring model | Floodlight over the canvas (Range 60, Brightness 2.2): fights stay readable and fair at night | 4 |
| `NightArea` / `NightAreaMain` parts | Area lights over shops, gyms, boards, wheel, hall, grove, shrine | 34 |
| Ring gantry spotlights, braziers, rebirth crystal, equipment FX lights | Unchanged, always on | - |

Signs (SurfaceGui) already had `LightInfluence = 0`, so they stay readable at night.

## Fairness and accessibility
- Night never hides information: rings are floodlit, the fight HUD, windup glint, hit numbers and clash burst do not depend on the time of day.
- Night grading is a cool tint with raised ambient, not darkness. Checked in a Studio playtest at 22:00: ring, pads, animal and HUD readable.

## Tests (2026-12-08, Studio)
- `DayNightOffset` set for 22:00: client clock 22.18, `Night` 1.00, Brightness 1.30; screenshot shows lit ring and readable HUD pill `NIGHT 22:21`.
- Not yet observed: a full 20-minute cycle in one session, sunrise and sunset colours on a phone.
