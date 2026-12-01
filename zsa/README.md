# ZSA Moonlander

Layout `6qBdX` in [Oryx](https://configure.zsa.io/moonlander/layouts/6qBdX/latest/0). Each version is an Oryx
revision, saved here as `moonlander_6qBdX_<revision>_<name>.json` (layout) and `.bin` (firmware):

| Name | Revision | Notes |
|---|---|---|
| original | `x9QqL5` | Copy of revision `EeYPWG` of the earlier layout `0Nonl` |
| v2 | `Krexzw` | Ctrl/Esc on Caps Lock, plain Z and `;`, Permissive Hold and Retro Tapping |
| v3 | `LvR6NM` | Symbol and navigation layers on right thumb holds, HJKL arrows, Caps Word |
| v4 | `jZjpv7` | Hold `;` for layer 2, as in the original |
| v5 | `B4KaRA` | Hold Enter for Option, for AeroSpace and Alt shortcuts |
| v6 | `Qzermz` | Layer 2: Ctrl, Option, Cmd, Shift on A S D F, thumbs pass through, no mouse keys |

Flash a `.bin` with Keymapp. Keymapp downloads the layout from Oryx, so only
flash firmware built by Oryx: a locally built one makes Keymapp fail with
"We couldn't get your layout information from our servers".

## Change the layout

Oryx can't import files, so `oryx.mjs` edits a layout through the same API the
Oryx editor uses. It needs Node and Brave.

1. `node oryx.mjs browser`, then sign in to Oryx in the window it opens.
2. Copy the latest `.json` and edit its keys (see below).
3. `node oryx.mjs new 6qBdX` starts a new revision and prints its ID. Oryx
   can't change a compiled revision.
4. `node oryx.mjs apply 6qBdX <revision> <file.json>` sets the keys and config.
5. `node oryx.mjs compile 6qBdX <revision> <name>`. The name becomes the revision
   description, which can't change after compiling.
6. `node oryx.mjs pull 6qBdX <revision> <name>` saves the JSON and firmware here.
   Delete the edited copy from step 2.

`node oryx.mjs status 6qBdX` lists the revisions.

## Key format

`revision.layers[n].keys` holds 72 keys. Each half is listed row by row, left
to right:

- Left half `0`-`35`: rows of 7, 7, 7, 6 and 5 keys (`0`-`31`), red thumb key
  `32`, thumb keys `33`-`35`.
- Right half `36`-`71`: rows of 7, 7, 7, 6 and 5 keys (`36`-`67`), red thumb key
  `68`, thumb keys `69`-`71`.

A key has `tap`, `hold`, `doubleTap` and `tapHold` actions, each with a `code`.

- Tap Esc, hold Ctrl: `tap.code: "KC_ESCAPE"`, `hold.code: "KC_LEFT_CTRL"`.
- Hold for layer 1: `hold: {code: "MO", layer: 1}`. Toggle layer 1: `tap: {code: "TG", layer: 1}`.
- Pass through to the layer below: `tap.code: "KC_TRANSPARENT"`.

Oryx names some keycodes differently from QMK, for example `CAPS_WORD` and
`KC_PGDOWN`. Copy an existing key, or look the code up in Keymapp's `metadata`
table in `~/Library/Application Support/.keymapp/keymapp.sqlite3`. Settings
such as Permissive Hold are in `revision.config`.
