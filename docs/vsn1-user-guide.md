# VSN1 user guide — draft

This guide documents the VSN1 profile currently in `src/vsn1`. It covers the
keyboard, every channel page, the Euclidean page, and the screensaver. MIDI
indicators show commands observed by Grid unless a section says otherwise; they
do not measure audio or CV.

![VSN1 page map and Euclidean display](illustrations/vsn1-pages.svg)

## Page and channel navigation

The VSN1 has a keyboard/monitor mode for channels 1–8 and a separate Euclidean
mode. The Euclidean page is also the ninth slot in the channel-button navigation:
from Returns, press **Next** to enter Euclidean; from Euclidean, **Previous**
returns to Returns and **Next** wraps to Overtone. The bottom utility button
continues to toggle Euclidean mode from any channel.

| Control | Keyboard / monitor mode | Euclidean mode |
| --- | --- | --- |
| Channel button 11 | Previous channel, wrapping 1 to 8 | Return to Returns |
| Channel button 12 | Next channel, wrapping 8 to 1 | Return to Overtone |
| Bottom utility/page button | Enter Euclidean mode | Return to keyboard/monitor mode |
| Encoder turn | Octave, or scale/root while holding the matching small button | Edit the selected lane according to held pads |

Each channel remembers its scale, root, and octave while you switch channels.
New channels start at C2, with the current default scale. Hold button **9** and
turn the encoder to change scale. Hold button **10** and turn to change root by
semitones. Turn without either held to change octave. Root range is C0–B5.

![Keyboard controls](illustrations/vsn1-control-map.svg)

## Eight channel pages

| Channel | Page | Pads and encoder | Display |
| ---: | --- | --- | --- |
| 1 | Overtone / Tides | Pads 0–7 send chromatic notes 48–55. With envelope mode off, hold pad 4–7 and turn to adjust volume 1–4. | Four Tides controls and either an ADSR illustration or four volume meters. |
| 2 | TwinCussion | Pads 0–7 send chromatic notes 48–55. | A VCO, B VCO, EG2 meters; notes 48 and 49 briefly flash the corresponding half of the screen. |
| 3 | Plaits | Pads play in the selected scale/root/octave. Encoder button toggles PO16 shift for channel 3. | Estimated model name, Harmonics, Timbre, Morph, last MIDI note, and an ADSR illustration. |
| 4 | Disting NT | Pads play in the selected scale/root/octave. Encoder single-click toggles PO16 shift; double-click toggles the Disting envelope mode. | Transpose, Gain, Loop, note, and either the ADSR illustration or a blank lower panel. |
| 5 | OP-1 | Pads 0–7 select Hundekraft User slots 1–8. Encoder button switches Synth/Drum mode. | Centered `Synth: User n` or `Drum: User n`, plus the matching observed envelope. |
| 6 | Proteus | Pads play in the selected scale/root/octave. | Keyboard. The current profile does not show a Proteus patch name or parameter monitor. |
| 7 | Morphagene | Pads 0–3 send Play, Rec, Splice, Shift notes 48–51. Play latches; the other triggers are momentary. Hold pads 4–7 and turn for Gene Size, Slide, Morph, Organize. | Four control meters and observed MIDI gate states for the four triggers. |
| 8 | Returns | Pads do not send notes. | Four-by-four meter grid for PO16 bank 3 / MIDI channel 8. |

### Overtone / Tides — channel 1

Pads always send chromatic notes 48–55; scale, root, and octave do not transpose
them. The top meters show CC71–74 as Frequency Shift, Level, Shape, and Smooth.
These names are provisional because the routing sheet had not confirmed that CC
assignment. The ADSR line uses observed channel 1 CC7/1/2/10 values and is a
relative illustration, not a calibrated envelope-time graph.

The encoder uses a short-click/double-click gesture. A single click toggles PO16
shift after the double-click window. Double-click switches the local display
between ADSR and volume meters; entering volume mode resets CC81–84 to zero.
With volume meters visible, hold pad 4, 5, 6, or 7 and turn to edit CC81, 82, 83,
or 84 respectively. The display-mode toggle is local; it does not send a Tides
envelope-mode command.

### TwinCussion — channel 2

Pads send chromatic notes 48–55. The meters observe CC71 A VCO, CC72 B VCO, and
CC73 EG2. Note 48/49 briefly flashes the left/right screen half as feedback for
the A/B trigger commands. This is a MIDI-command flash, not an output-voltage
measurement. CC7/1/2/10 envelope values are not shown on this page.

### Plaits — channel 3

The pads play the selected scale. The monitor shows raw observed CC values for
CC71 model, CC72 Timbre, CC73 Morph, and CC74 Harmonics, plus the last received
or locally played note. Model and chord names are marked `EST` until the FH-2
voltage range, offsets, and physical attenuverters have been calibrated. Chord
labels appear only for the estimated String Machine, Chiptune/Arps, and Chords
engines. They identify a chord family, not the full voicing. CC7/1/2/10 are
shown in the ADSR illustration as raw values.

The encoder button toggles PO16 shifted CCs for channel 3. The shifted PO16 row
uses CC71–74; the unshifted row uses CC7/1/2/10. Catch the physical knob after
switching shift before changing its value.

### Disting NT — channel 4

The monitor shows raw CC71 Transpose and CC72 Gain, CC85 Loop (unless the
configured `DIST_LOOP_CC` is changed), and the last received or locally played
note. ADSR uses CC7/1/2/10. The graph reports relative raw values, not calibrated
times. The envelope mode is controlled by CC86: values 64–127 mean on and 0–63
mean off. If mode has not been observed, the page marks it unknown and keeps
the current envelope illustration.

Encoder single-click toggles PO16 shift. Double-click sends CC86 on/off to the
Disting. CC85 must also be mapped to Loop in the Disting preset. Grid cannot
change the Disting's internal parameter assignments.

### OP-1 — channel 5

Set Hundekraft KEYS to MIDI channel 5. Pads 0–7 select User slots 1–8 using
CC50, 51, 52, 21, 22, 23, 24, 25. A pad sends 127 while pressed and 0 when
released. The encoder button toggles Synth/Drum mode: CC7 selects Synth and
CC8 selects Drum. The screen displays the selected mode and slot. It shows an
ADSR-style illustration from observed mode-specific CCs, when present; the
values are not inferred from the OP-1 audio.

### Proteus — channel 6

This is a scale-aware keyboard page. The current VSN1 implementation does not
display patch names or expose Proteus parameter controls.

### Morphagene — channel 7

Pads 0–3 send Play note 48, Rec 49, Splice 50, and Shift 51 on MIDI channel 7.
Play toggles between latched Note On and Note Off; the remaining pads send
momentary Note On/Off. Configure the receiving FH-2 gates to match those note
numbers. The page displays the observed MIDI gate state, not actual recording,
splice, or playback state.

Pads 4–7 are encoder modifiers, not notes. Hold one and turn to edit CC7 Gene
Size, CC1 Slide, CC2 Morph, or CC10 Organize. The encoder changes the last
observed value by one, clamped to 0–127; an unknown value starts from zero.

### Returns — channel 8

This monitor mirrors PO16 bank 3 as a four-column, four-row grid of raw CC
values on MIDI channel 8. It is monitor-only; pads send no notes. CCs increase
down each column:

| Column | CCs from top to bottom |
| --- | --- |
| 1 | 7, 1, 2, 10 |
| 2 | 71, 72, 73, 74 |
| 3 | 75, 76, 77, 78 |
| 4 | 79, 80, 81, 82 |

## Euclidean page — FH-2 outputs 21–24

The page controls four Euclidean patterns on MIDI channel 9. Pad pairs select
patterns and their parameters. The screen displays one lane per output. Blue
filled marks are pulses; outlined marks are rests; the magenta outline is the
current displayed playhead. The right-side fraction is **pulses / steps** (for
example, `5/16`), not the current step. The current step is conveyed by the
moving magenta outline. Each lane stretches its steps across the available
width, up to the FH-2 limit of 32 steps.

| Gesture | Effect |
| --- | --- |
| Tap pad 0–3 | Select pattern 1–4, outputs 21–24 |
| Hold pad 0–3 and turn | Change pulses (hits) for that pattern |
| Hold matching pad 4–7 and turn | Change steps (pattern length) |
| Hold both pads in a pair and turn | Change rotation |

| Pattern / output | Pulses CC | Steps CC | Rotation CC | Initial steps / pulses / rotation |
| --- | ---: | ---: | ---: | ---: |
| 1 / 21 | 7 | 71 | 75 | 16 / 5 / 0 |
| 2 / 22 | 1 | 72 | 76 | 12 / 5 / 2 |
| 3 / 23 | 2 | 73 | 3 | 8 / 3 / 0 |
| 4 / 24 | 10 | 74 | 4 | 16 / 7 / 4 |

CC values 0–127 are quantized to the available range: pulses 0–32 (and never
more than the step count), steps 1–32, rotation 0–steps−1. The first time the
page opens after VSN1 starts, it sends the initial values above to the FH-2.
Later edits update the local drawing and send their corresponding CC. The
page does not read saved pattern values back from the FH-2 preset.

### Clock and transport

MIDI transport and MIDI Clock are separate messages: Start/Continue/Stop set
transport state, while Clock pulses (F8) provide the timing. Route both to the
FH-2 and VSN1 if you want them to follow the same transport. The VSN1 illustration
advances its playhead every six MIDI Clock ticks (a sixteenth-note display from
24 PPQN).

Each FH-2 Euclidean pattern has a Rate setting in its preset. Rate **6** means
sixteenth-note steps when driven by 24 PPQN MIDI Clock. Rate **Ext** (value 0)
advances a step on every incoming MIDI Clock pulse, which is much faster than
sixteenths at 24 PPQN. This Rate value is separate from the FH-2's selected
clock source (`DIN`) and is not set by the Grid CC mapping.

On the FH-2 overview screen, a clock source in parentheses means clock pulses
are arriving but the clock is stopped (for example, it is waiting for MIDI
Start). `DIN` without parentheses means the FH-2 considers the DIN clock running.

There is a known unresolved hardware issue: internal FH-2 clock has been
observed to play the patterns, while DIN clock has not yet been confirmed to
produce the expected output in this setup. If the FH-2 shows `DIN` without
parentheses but the assigned outputs remain silent, verify that F8 clock pulses
continue during playback, the per-pattern Rate is appropriate (try 6 for
sixteenths), the Euclidean outputs are assigned to 21–24 in the Configuration,
and the current pattern has at least one pulse. The transport-start behavior in
this exact rig is still being checked.

## Screensaver

After ten minutes without local controller activity, the screensaver overlays
the current VSN1 page. Incoming MIDI clock keeps Euclidean animation moving but
does not count as user activity. Pressing a pad or turning a control wakes the
display. In the Grid layout, the left PBF4 utility button starts the group
screensaver.

## Visual key

![Example VSN1 pages and Euclidean lane legend](illustrations/vsn1-page-examples.svg)

The [OP-1 Hundekraft MIDI notes](op1-midi-control.md) have extra setup context
for the OP-1's KEYS channel and User slot commands.

