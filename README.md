# Grid Modules

> **Local startup update:** Manual staged loading passed on VSN1, including after power cycling. `VSN1` now uses automatic staged loading. Preview this updated profile without Store first and confirm `VSN READY`; automatic startup still needs hardware validation. See [startup investigation](docs/vsn1-startup-investigation.md).

Custom profiles for Cooper's Intech Grid rig: two PBF4s, PO16 and VSN1R.
The VSN1 combines a playable keyboard, eight channel-specific views, and a
control/display page for four FH-2 Euclidean trigger patterns.

[Draft VSN1 user guide with illustrations](docs/vsn1-user-guide.md) documents
every VSN1 page, its pad and encoder behavior, MIDI assignments, and display
indicators.

## Physical layout

| Module / profile | X | Y |
| --- | ---: | ---: |
| PO16 / `PO16` | 0 | 0 |
| VSN1 / `VSN1` | -1 | 0 |
| PBF4-2 / `PFB4-2` | -2 | 0 |
| PBF4-1 / `PFB4-1` | -3 | 0 |

Left to right: **PFB4-1 → PFB4-2 → VSN1 → PO16**. USB connects to **PO16**, used as coordinate (0,0). All modules share the same orientation.

Profile-guarded immediate sends keep cross-module controls independent of these coordinates. Existing profile routing and MIDI feedback remain valid with PO16 as the USB entry module.

## Load the setup

1. Put the JSON profiles in Grid Editor's configured `configs` folder.
2. On each module, **Clear**, load its matching profile, then **Store**.
3. Use a recent Grid Editor with the File Manager package enabled; bundled Lua files
   must be loaded along with the event handlers.
4. On VSN1, the bottom utility/page button switches **keyboard/monitors <-> FH-2 Euclidean**.

## VSN1 keyboard / monitors

| Control | Action |
| --- | --- |
| Pads 0-7 | Play notes in the selected key |
| 11 / 12 | Previous / next MIDI channel; Euclidean is the slot after Returns |
| Hold 9 + wheel | Scale |
| Hold 10 + wheel | Root |
| Wheel without buttons | Octave |

The bottom utility button toggles the Euclidean page from any channel. The eight
channel pages are Overtone, TwinCussion, Plaits, Disting NT, OP-1, Proteus,
Morphagene, and Returns. Their complete pad, encoder, display, and MIDI details
are in the [VSN1 user guide](docs/vsn1-user-guide.md).

## FH-2 Euclidean page

The bottom utility/page button toggles between the keyboard/monitor view and this
four-lane page. The lanes show patterns 1-4 on FH-2 outputs 21-24. Each pattern
uses the full row width for its active step count, up to the FH-2 maximum of 32.
The fixed right-side counter shows **pulses / steps**; the moving magenta outline
shows the displayed playhead. Pulse steps are blue and rests are outlined.

| VSN1 control | Action |
| --- | --- |
| Tap pads 0-3 | Select patterns 1-4 / outputs 21-24 |
| Hold pad 0-3 + turn encoder | Change that pattern's Pulses |
| Hold matching pad 4-7 + turn encoder | Change its Steps |
| Hold both pads in a pair + turn encoder | Change that pattern's Rotation |

The page sends MIDI channel 9 CCs. First time the page is opened after profile
startup, it initializes the four patterns to the values shown in the table and
sends those values to the FH-2. Later edits update both the local display and FH-2.
The FH-2 does not return its saved pattern values to Grid, so the page follows
controller edits rather than reading a pre-existing FH-2 preset.

| Pattern / output | Pulses CC | Steps CC | Rotation CC | Startup values (steps / pulses / rotation) |
| --- | ---: | ---: | ---: | --- |
| 1 / 21 | 7 | 71 | 75 | 16 / 5 / 0 |
| 2 / 22 | 1 | 72 | 76 | 12 / 5 / 2 |
| 3 / 23 | 2 | 73 | 3 | 8 / 3 / 0 |
| 4 / 24 | 10 | 74 | 4 | 16 / 7 / 4 |

In the FH-2 Configuration Tool, assign the Euclidean generator outputs to 21-24
and set each pattern's Rate to **6** for sixteenth-note steps from 24 PPQN MIDI
Clock. Rate **Ext** advances on every MIDI Clock pulse. Set Gate Length to **0**
for fixed trigger pulses. Leave Off Output unassigned unless you also want
triggers on non-pulse steps. Create the channel 9 mappings from the table. Route
MIDI Clock (F8) and transport (Start/Continue/Stop) to both the FH-2 and VSN1.
On the FH-2 overview, `DIN` without parentheses means the clock is running;
parentheses mean clock is arriving but stopped. DIN pattern output in this rig
remains under investigation; see the [full guide](docs/vsn1-user-guide.md#clock-and-transport).

## PBF4 and PO16 shortcuts

- Middle PBF4 bottom utility/page button: PO16 bank **1-4 / 5-8**.
- Left PBF4 bottom utility/page button: start the group screensaver.
- Hold a PBF4 channel button: corresponding PO16 shifted CCs.
- Double-tap the left PBF4's rightmost button: channel 4 CC85, **127 ON / 0 OFF**;
  map CC85 to Loop in the Disting preset. VSN1's loop indicator follows directly.
- Incoming CCs update pot/fader target LEDs. After receiving a value or changing
  a bank/shift, catch the target before the physical control sends a change.

PO16 normal row CCs: **7, 1, 2, 10**. Shifted row CCs: **71, 72, 73, 74**.
PBF4 normal pot CC75 (held channel button: CC77), fader CC76. MIDI channels follow
columns 1-4 on the left PBF4 and 5-8 on the middle PBF4.

## Screensaver

After ten minutes without keyboard-mode activity, colored dots blink over black.
Entry shows a black-only frame; every frame clears the complete background.
The screensaver overlays the current view after ten minutes without controller
activity. Incoming clock keeps the playhead in sync but does not count as user
activity; using a pad or encoder wakes the display.
Physical activity wakes the group without wake-message loops.

## Persistent VSN1 logs

While connected to FH-2, VSN1 logs startup checkpoints, caught Lua errors,
clock/transport events and periodic health snapshots to root files
`/vsn-debug.log` and `/vsn-debug-previous.log` (8 KB each). After reconnecting
to the Mac, read/copy both through Grid Editor File Manager before any erase.
Routine data is batched; the final event of a hard crash/power loss may be
missing. This is not an ESP32 panic dump. See [logging details](docs/persistent-debug-logs.md).

## Memory

The latest local pass compacts rhythm/MIDI data, shares display geometry and
collects temporary startup allocations. Desktop native Lua comparisons and the
remaining hardware checks are in [memory trimming](docs/lua-memory-trimming.md).

## Settings, development and validation

System -> Setup exposes dot count/brightness and the Disting Loop CC. Loop
defaults to CC85.

```sh
npm ci --ignore-scripts
npm run check
python3 tools/sync_profiles.py        # after editing Lua
```

`configs/` contains ready-to-load profiles; `src/` holds their Lua; `tests/`
contains host simulations; `docs/` and `output/pdf/` contain the guide. The
simulation tests cover clock/transport, note cleanup, controls, routing, pickup,
ADSR, and LCD command budgets. Hardware clock routing, timing and display behavior
still need verification on the connected modules.

References: [Grid AI guide](https://docs.intech.studio/guides/grid/grid-ai/Grid-AI/),
[MIDI Sync](https://docs.intech.studio/wiki/more/midi-sync/),
[MIDI routing](https://docs.intech.studio/reference-manual/grid-functions/module/).
