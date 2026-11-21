# Plaits monitor

Reload and Store both **updated po16** and **New VSN1R** after this change.
The VSN1 profile bundles `vsn1.lua` and `plaits_monitor.lua`; the PO16 profile
bundles `po16.lua`. Files in `src` are editing copies, not a live connection
to the hardware. Rebundle them into the profiles before loading changes.

## Channel 3 monitor

In keyboard mode, selecting MIDI channel 3 replaces the keyboard graphic with
a Plaits monitor. The pads still play normally. Channel 4 has its own envelope/loop monitor; the other channels retain the keyboard.
Orbit retains its sequencer display, including when channel 3 is selected.

The monitor uses native 8-pixel bitmap text and a frame budget below the 2 KB
firmware drawing queue. CC changes are coalesced into 80 ms refreshes.

The monitor uses two panels: the upper half shows model name and three rotary
indicators (Harmonics centered above Timbre and Morph); the lower half draws
a four-segment solid ADSR line graph with raw A/D/S/R values. Attack/decay/release each change their own horizontal span without rescaling
the other stages. Sustain sets the hold level; the Attack peak remains fixed.
Zero time has zero width. All-zero controls show a flat baseline, including before
any envelope CCs arrive. Sustain zero can still show an Attack/Decay peak when
those times are nonzero. This is a parameter
illustration, not an audio oscilloscope or calibrated envelope-time readout.

| CC | Label |
|---|---|
| 71 | Mode / synthesis engine |
| 72 | Timbre |
| 73 | Morph |
| 74 | Harmonics |
| 7 | Attack (FH-2) |
| 1 | Decay (FH-2) |
| 2 | Sustain (FH-2) |
| 10 | Release (FH-2) |

Move each normal and shifted channel-3 PO16 knob once to populate the display.
Unobserved values show `--`. The VSN1 System Setup enables MIDI voice reception
from internal Grid modules and external MIDI sources, preserving the existing
USB-forwarding flag, and registers `self.midirx_cb`. Only channel 3 CCs update
the monitor. This does not depend on the modules' positions and never echoes MIDI.
The PO16's older direct-position notification remains a compatibility path;
duplicate values are ignored. `LAST ROOT` tracks channel-3 Note On messages
received by the VSN1, plus notes played locally, rather than detecting audio pitch.

## Engine and chord estimates

The engine/chord names assume official Plaits 1.2, its final official firmware.
They are labeled `EST` because the FH-2 CV range, selected model offset,
Harmonics panel setting and attenuation are not yet verified. Raw CC values
are observed commands; they are not confirmation of the sound engine's state.
ADSR values are displayed as CC numbers, not inferred milliseconds.

Engine numbers follow firmware order: new/blue bank, green bank, red bank.
The model estimate assumes that CC 0..127 reaches the entire 24-model range.

| Number | Engine |
|---|---|
| 1 | Virtual analog with filter |
| 2 | Phase distortion/modulation |
| 3 | Six-operator FM bank 1 |
| 4 | Six-operator FM bank 2 |
| 5 | Six-operator FM bank 3 |
| 6 | Wave terrain |
| 7 | String machine |
| 8 | Chiptune/chords/arpeggios |
| 9 | Virtual analog |
| 10 | Waveshaping |
| 11 | Two-operator FM |
| 12 | Granular formant |
| 13 | Harmonic oscillator |
| 14 | Wavetable |
| 15 | Chords |
| 16 | Speech |
| 17 | Granular swarm |
| 18 | Filtered noise |
| 19 | Particle noise |
| 20 | Inharmonic string |
| 21 | Modal resonator |
| 22 | Bass drum |
| 23 | Snare drum |
| 24 | Hi-hat |

Stock Harmonics chord order, low to high:

1. Octaves
2. Fifth
3. Suspended fourth
4. Minor
5. Minor seventh
6. Minor ninth
7. Minor eleventh
8. Six/nine
9. Major ninth
10. Major seventh
11. Major

The estimate models the stock 11-step chord quantizer's 1.02 scale factor and
0.075 hysteresis. Chord labels appear only for estimated engines 7, 8 and 15.
Timbre can change inversions/voicings; this display labels the chord family,
not a complete transcription of the resulting audio.

Calibration settings live in `M.mapping` in `plaits_monitor.lua`. Do not set
`calibrated=true` until the model range, offsets and Harmonics range match the
FH-2 configuration and physical Plaits controls. Custom firmware or chord tables
require corresponding changes to the lookup tables.

Sources:

- [Official firmware notes](https://pichenettes.github.io/mutable-instruments-documentation/modules/plaits/firmware/)
- [Firmware engine registration order](https://github.com/pichenettes/eurorack/blob/master/plaits/dsp/voice.cc)
- [Stock chord table](https://github.com/pichenettes/eurorack/blob/master/plaits/dsp/chords/chord_bank.cc)
- [Chord parameter scaling](https://github.com/pichenettes/eurorack/blob/master/plaits/dsp/chords/chord_bank.h)

## Orbit sequencer

The side page button switches between keyboard/monitor and Orbit.
Orbit replaces the former balls mode. See the README and user guide for its
four tracks, controls, and required external MIDI Clock.

## Checks

`tests/vsn1_keyboard.lua` checks keyboard note releases and control gestures.
`tests/orbit.lua` checks external MIDI clock, transport, editing and note cleanup.
`tests/po16_monitor.lua` checks all 128 bank/shift/alternate mapping cases.
Tests use stubbed Grid APIs; hardware timing and display behavior still need
physical verification.

The envelope release endpoint is pinned to the right edge of the axis.
The sustain hold fills unused horizontal space, while Attack, Decay and
Release keep independent widths. Zero Release drops vertically at that edge.

## Keyboard and monitor controls

| Control | Action |
| --- | --- |
| 11 | Previous MIDI channel (wraps through all eight) |
| 12 | Next MIDI channel (wraps through all eight) |
| Hold 9 + turn | Scale |
| Hold 10 + turn | Root note |
| Turn with no small button held | Octave |

All keyboard-mode views share an instrument/channel label on the left and the
current scale right-aligned beside it. The root is right-aligned directly below
at the former Sample-label height. There are no footer control hints. Ball-mode
controls remain gravity on 9, size on 10, channel arrows on 11/12 and unheld
turn for scale. Held notes retain their original channel/pitch for Note Off.
