# Grid Modules

Custom profiles for Cooper's Intech Grid rig: two PBF4s, PO16 and VSN1R.
The VSN1 combines a playable keyboard, Plaits and Disting parameter monitors,
and a four-track **Orbit Euclidean sequencer driven by incoming MIDI Clock**.

[User guide PDF](output/pdf/Grid-Modules-User-Guide.pdf)

## Physical layout

| Module / profile | X | Y |
| --- | ---: | ---: |
| PO16 / `updated po16` | 0 | 0 |
| VSN1 / `New VSN1R` | 0 | -1 |
| Middle PBF4 / `pfb4 - 2` | -1 | -1 |
| Left PBF4 / `pfb4-1` | -2 | -1 |

Profile-guarded immediate sends keep cross-module controls independent of these coordinates.

## Load the setup

1. Put the JSON profiles in Grid Editor's configured `configs` folder.
2. On each module, **Clear**, load its matching profile, then **Store**.
3. Use a recent Grid Editor with the File Manager package enabled; bundled Lua files
   must be loaded along with the event handlers.
4. On VSN1, the bottom utility/page button switches **keyboard/monitors <-> Orbit**.

## VSN1 keyboard / monitors

| Control | Action |
| --- | --- |
| Pads 0-7 | Play notes in the selected key |
| 11 / 12 | Previous / next MIDI channel, wrapping 1-8 |
| Hold 9 + wheel | Scale |
| Hold 10 + wheel | Root |
| Wheel without buttons | Octave |

Scale is right-aligned beside the instrument/channel; root is directly beneath it.
Channel 3 shows Plaits controls and ADSR. Channel 4 shows Disting ADSR and loop
state; sample display is intentionally omitted. Both envelope drawings end at
the right edge and preserve zero-time vertical stages and a flat zero envelope.

## Orbit replaces ball mode

Based on the community/recommended **Orbit** profile for VSN1, cloud ID
`Ql1asJtLjEodc6GA02Ya`. The original Lua is preserved in `references/orbit/`.
The four concentric colored rings are independent Euclidean tracks, each with
1-16 steps, hits, rotation and a note chosen from the shared keyboard scale.

| Control in Orbit | Action |
| --- | --- |
| Pads 0-3 | Select tracks 1-4 |
| Hold a pad 0-3, then release | Randomize that track (default hold 700 ms) |
| Pads 4-7 | Mute/unmute tracks 1-4 |
| Small button 9 | Edit HITS with the wheel |
| Small button 10 | Edit STEPS |
| Small button 11 | Edit ROTATION |
| Small button 12 | Edit NOTE; press again for ROOT, again for SCALE |
| Short wheel press/release | Arm/restart or pause local playback |
| Hold wheel + turn | Velocity; source-clock tempo is not changed |
| Hold wheel without turning, then release | Randomize all tracks |
| Bottom utility/page button | Return to keyboard and release all notes |

Orbit uses the MIDI channel selected before entering the mode. Root, scale and
octave come from the keyboard settings. Track patterns/mutes survive switching
between modes until the profile is reloaded or power is cycled; Store does not
write live Lua edits back into the source profile.

### MIDI Clock is required

**No internal clock or free-running fallback is used.** Route clock and transport
from the Octatrack/DAW through the existing MIDI rig to Grid. MIDI Clock is not
channel-specific. If using FH-2 USB hosting, confirm that real-time messages
are forwarded to the Grid USB device as well as ordinary notes/CCs.

- MIDI Clock: 24 pulses/quarter; Orbit advances one sixteenth every six clocks.
- Start (250): restart all tracks at step 1 on the next Clock.
- Continue (251): resume from the stopped position.
- Stop (252): stop immediately and release generated notes.
- Loss of clock after it has been received: after 750 ms, stop and release notes.
- No clock after manually arming: wait; do not generate notes from display timers.
- In keyboard mode, incoming transport is observed without sequencing. Entering
  Orbit during a running transport joins the next six-clock boundary.

`SYNC`, `WAIT`, `PAUSE`, or `LOST` appears on the Orbit display. Generated notes
are never accompanied by outgoing MIDI Clock or Start/Stop from this profile.
RTM reception is enabled across the four loaded profiles during VSN1 setup.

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
Active Orbit mode and held notes are protected from screensaver activation.
Physical activity wakes the group without wake-message loops.

## Settings, development and validation

System -> Setup exposes dot count/brightness, Disting Loop CC, Orbit velocity,
and randomization hold time. Loop defaults to CC85; Orbit velocity to 100.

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
