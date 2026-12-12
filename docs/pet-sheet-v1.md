# NoisyClass Pet Sheet v1

Status: v1 (plan 010, HU-01). Version: 1.

A pet sheet describes a NoisyClass pet as data: one image with every frame
of every state, and a manifest (`pet.json`) that says what each row is. The
app's sheet engine (plan 010, HU-03) plays any valid sheet as a pet, with
the same behaviour as the pets drawn in code (walk, tricks, sad, asleep).

The rules below are checked by `PetSheetManifest.parse` and
`PetSheetValidator` (`lib/domain/pet_sheet/`). Where this document and the
code disagree, the code is a bug: fix it or bump the version.

## 1. Files

A pet is a folder with two files:

| File | What |
|------|------|
| `pet.json` | The manifest (section 2), UTF-8 JSON. |
| the sheet | The image named by `image` in the manifest: PNG or WebP, RGBA, transparent background. |

- WebP must be **lossless** (lossy WebP moves pixels under the ground line
  and into empty cells). Convert from the exporter's PNG with
  `cwebp -lossless -exact sheet.png -o sheet.webp`.
- Fully transparent pixels must have RGB 0 (no hidden colour).

## 2. Manifest

```json
{
  "version": 1,
  "id": "kitten",
  "name": { "es": "Gatito", "en": "Kitten" },
  "semantics": {
    "es": "Un gatito pasea por el paisaje. El nivel de ruido se lee en el medidor.",
    "en": "A kitten walks across the landscape. The noise level is on the meter."
  },
  "image": "sheet.png",
  "cell": { "width": 312, "height": 338 },
  "groundLine": 318,
  "author": "NoisyClass contributors",
  "license": "Own art, drawn in code (see ASSETS_LICENSES.md)",
  "rows": [
    { "state": "walk", "mode": "loop", "durations": [112, 112, 112, 112, 112, 112, 112, 112] },
    { "state": "idle", "mode": "loop", "durations": [3850, 150] },
    { "state": "sad-enter", "mode": "once", "durations": [120, 120, 120, 120] },
    { "state": "sad", "mode": "loop", "durations": [200, 200, 200, 200, 200, 200, 200, 200] },
    { "state": "sleep-enter", "mode": "once", "durations": [120, 120, 120, 120, 120, 120] },
    { "state": "sleep", "mode": "loop", "durations": [400, 400, 400, 400, 400, 400, 400, 400] },
    { "state": "trick-wash-face", "mode": "once", "gentle": true, "durations": [167, 167, 167, 167, 167, 167, 167, 167, 167, 167, 167, 167] },
    { "state": "trick-stretch", "mode": "once", "durations": [200, 200, 200, 200, 200, 200, 200, 200, 200, 200, 200, 200] }
  ]
}
```

| Field | Type | Rule |
|-------|------|------|
| `version` | integer | `1`. |
| `id` | string | `^[a-z][a-z0-9-]{0,31}$`. |
| `name.es`, `name.en` | string | Shown in the theme picker. 1–40 characters. |
| `semantics.es`, `semantics.en` | string | Screen-reader label of the play area. 1–200 characters. |
| `image` | string | File name in the same folder, ending in `.png` or `.webp`. No `/`, `\` or `..`. |
| `cell.width`, `cell.height` | integer | Pixels, 64–512 each. Default **312 × 338** (1.625 times Codex's cell, so the biggest sheet fits in 4096 px). The whole sheet, `columns × cell.width` by `rows × cell.height`, is at most **4096 px a side**. |
| `groundLine` | integer | Pixels from the top of a cell to the floor the pet stands on (section 4). Between the safety margin and `cell.height − margin`. |
| `author`, `license` | string | 1–200 characters. Also recorded in `ASSETS_LICENSES.md` when the sheet ships. |
| `rows` | array | One entry per image row, top to bottom (section 3). |

Each row:

| Field | Type | Rule |
|-------|------|------|
| `state` | string | A state from section 3. Each state at most once. |
| `mode` | string | `loop` or `once`: must be the mode section 3 gives the state. |
| `durations` | integer array | One entry per frame, in ms, 1–10 000. 1 to **12** frames. |
| `gentle` | boolean | Tricks only; optional, default `false`. |

Unknown fields are ignored (so a later minor addition does not break v1
readers). Unknown states are an error (they are usually typos).

## 3. States

| State | Mode | Required | What the app does with it |
|-------|------|----------|---------------------------|
| `walk` | loop | yes | Walks facing right. Walking left, the app **mirrors** it unless `walk-left` exists. |
| `walk-left` | loop | no | Walking left, drawn facing left. |
| `idle` | loop | yes | Standing still. Its **first frame** is the still image the app shows with reduced motion (walking slowly). |
| `sad-enter` | once | yes | From standing to sad (sits or shrinks). Also played when an alert cuts a trick short. |
| `sad` | loop | yes | Sad, crying. |
| `sad-exit` | once | no | Back to standing. If missing, the app plays `sad-enter` **backwards**. |
| `sleep-enter` | once | yes | From standing to asleep (curls up). Waking up plays it backwards. |
| `sleep` | loop | yes | Asleep. The app draws the "z" over it. |
| `trick-<name>` | once | 2 to 4 | A trick done in place, standing to standing. `<name>`: `[a-z0-9]+(-[a-z0-9]+)*`. **Exactly one** has `"gentle": true`: the only trick with reduced motion. |

The app also draws the alert's shake (it moves the whole area): never draw
it in the sheet.

The image has as many rows as `rows` and as many columns as the longest row
(`columns = max(frames)`). Cells after a row's last frame are unused and
must be fully transparent.

## 4. Drawing rules

- Same scale in every frame of every row; the pet faces **right** (except
  `walk-left`).
- Its feet stand on the ground line: the lowest row of the figure is at most
  the **ground tolerance** above it, and nothing of the figure goes below
  it. In rows played `once` (tricks, `sad-enter`, `sad-exit`,
  `sleep-enter`) the first and last frame touch the ground and the frames in
  between may leave it (a hop, curling up). Looping rows always touch it.
- Rows played `once` link the states without a jump: tricks start and end
  in the standing pose of `idle`; `sad-enter` and `sleep-enter` start
  standing and end on the first frame of `sad` and `sleep`; `sad-exit`
  goes from the first frame of `sad` back to standing.
- Nothing within the **safety margin** of a cell's edge.
- No effects apart from the body (attached tears are fine; no dust, speed
  lines, sparkles), no shadows, no text, no background. An object the pet
  takes out and uses in a trick (the kitten's ball of yarn, a flower) is
  part of the figure: inside the cell, in the same style.
- No more than 3 flashes per second in any row (WCAG 2.3.1): no frame
  alternates large light and dark areas faster than that.
- Own art only; its source and licence in `ASSETS_LICENSES.md` when it ships.

### Numbers

- A pixel is **of the figure** when its alpha is ≥ 128 (anti-aliased edges
  below that do not count for the ground and empty-frame checks).
- **Ground tolerance**: `max(2, ceil(cell.height × 1 %))` px — 4 px at 338.
  For each frame let `bottom` be the lowest pixel row of the figure (0 at
  the top of the cell). Below ground: `bottom ≥ groundLine`. Off the ground
  (looping rows, and the first and last frame of `once` rows):
  `bottom < groundLine − tolerance`.
- **Safety margin**: `max(2, ceil(min(cell.width, cell.height) × 2 %))` px —
  7 px at 312 × 338. No pixel with alpha > 0 in that band of any cell.

## 5. What the validator checks

Every problem is reported with its state, row and frame where it applies;
a sheet with any problem is invalid. A valid sheet reports nothing.

1. Manifest: valid JSON object, every required field, values in range
   (section 2), required states present, 2–4 tricks, exactly one gentle,
   each state's mode, no duplicate or unknown state.
2. Image size: exactly `columns × cell.width` by `rows × cell.height`,
   at most 4096 px a side (the texture limit of modest GPUs and of WebGL
   on phones; Flutter web decodes the whole image whatever size is asked
   for). The manifest is refused if its sheet would be bigger.
3. Each declared frame has at least one figure pixel (not empty).
4. Unused cells: every byte 0 (no alpha, no hidden colour).
5. Used cells: no hidden colour (alpha 0 with RGB ≠ 0). Limit: Flutter
   decodes images with colour multiplied by alpha, so colour hidden under
   alpha 0 in a PNG or WebP file is lost before the validator sees it (and
   can never show in the app). The check applies to the pixels the
   exporter draws; a file made outside it is not checked for this.
6. Ground: nothing below it; feet on it within the tolerance (section 4).
7. Safety margin: nothing in the band.

Sizes and counts are checked before anything is allocated or scanned, so an
absurd manifest is rejected, never crashes the tool or the app. The image's
size is read from its header and compared with the manifest before it is
decoded, so an image of absurd size is rejected the same way.

## 6. Tools

- **Exporter** (`tool/pet_sheet/`): draws a pet drawn in code (a
  `PetSheetArt`: its manifest, and its pose for each state and frame) into
  `pet.json`, `sheet.png` and `contact-sheet.png` (every frame by row, with
  the state's name, the cell edges and the ground line), and validates the
  result. It needs Flutter's engine, so it runs under `flutter test`:
  see the README section "Pet sheets".
- **Validator** for any sheet folder (PNG or WebP):
  `flutter test tool/pet_sheet/validate_pet_sheet_test.dart --dart-define=PET_SHEET=path/to/pet.json`.
- **Creating a pet**: the project skill `crear-mascota`
  (`.claude/skills/crear-mascota/SKILL.md`) walks through a new pet drawn
  in code, from sketch to a validated sheet in `assets/pets/<id>/`.

### How the app plays a sheet (plan 010, HU-03)
- It reads `pet.json` and the image from the app's assets only (never the
  disk or the network). It checks the image's size against the manifest
  and decodes it once per session, at its own size (the format keeps it
  within 4096 px a side). A sheet that fails leaves
  the landscape without its pet, and the error is reported in debug.
- The pet's box goes from the top of the cell to `groundLine`, and the
  ground line rests on the area's floor.
- Facing left, every row is mirrored except `walk-left`.
- From one rest posture to another (standing, sad, asleep) it plays a
  `once` row, forwards or backwards. Sad to asleep chains through standing.
  A change halfway turns the row back from the frame it is on. A trick cut
  by an alert goes straight to `sad-enter`. It does not move along nor take
  taps while it gets up or wakes.
- With reduced motion there are no transitions. Walking, it shows the
  first frame of `idle`, still; sad and asleep, the first frame of `sad`
  and `sleep`. Only the gentle trick plays.
- The app draws the alert's shake and the "z" itself, at a fixed point of
  the box, on the side the pet faces.

## 7. Compared with Codex pets

Source: the `hatch-pet` skill of `openai/skills`
(`skills/.curated/hatch-pet/`: `SKILL.md`, `references/animation-rows.md`,
`scripts/validate_atlas.py`; Apache-2.0), read on 2026-12-12.

| | Codex | NoisyClass v1 |
|---|---|---|
| Files | `pet.json` + `spritesheet.webp` | `pet.json` + PNG or WebP |
| Manifest | `id`, `displayName`, `description`, `spritesheetPath` | `id`, names and screen-reader texts in ES and EN, cell, ground line, rows with durations and mode, author, licence |
| Grid | Fixed 8 × 9 cells, 1536 × 1872 | Columns = longest row (≤ 12), one row per declared state |
| Cell | 192 × 208, fixed | Declared; 312 × 338 by default; sheet ≤ 4096 px a side |
| States | idle, running-right, running-left, waving, jumping, failed, waiting, running, review (coding-agent moods) | walk, idle, sad, sleep, 2–4 tricks (one gentle), with entry/exit rows (classroom moods) |
| Timing | Per-frame durations in the skill's docs, not in the file | Per-frame durations and mode in the manifest |
| Transitions | None (cut between rows) | `sad-enter` / `sad-exit` / `sleep-enter`, played forwards or backwards |
| Left | `running-left` row (may be mirrored after approval) | Mirrored `walk` unless `walk-left` |
| Checks | Exact size, ≥ 50 pixels per used cell, unused cells empty, transparent pixels RGB 0, no full background | Same spirit, plus ground line, safety margin, mode per state, ES/EN texts |
| Drawing | No shadows, glows, trails; attached effects only | Same, plus ground line, ≤ 3 flashes/s; "z" and shake drawn by the app |

NoisyClass does not read or write Codex pets (out of scope, plan 010).
