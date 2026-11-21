# VSN1 channel-4 monitor

Channel 4 shows a Disting monitor in place of the keyboard illustration.
The note pads keep their existing behavior. Orbit and the black-background
blinking-dot screensaver take priority as before.

The lower half uses the same envelope graph as channel 3. It listens to MIDI
channel 4 CC7 (Attack), CC1 (Decay), CC2 (Sustain) and CC10 (Release). Zero
Attack/Decay have zero width; a zero envelope stays flat. Unknown values show
`--`. Durations are relative CC positions rather than calibrated time values.

The upper half shows the instrument/channel at the upper left and current
scale right-aligned on the same row. ROOT is right-aligned directly below,
on the former SAMPLE-label row. LOOP is at the left of that row; NOTE is below.
The sample field and sample-selector setting have been removed for now.
Loop listens to channel 4 CC85: 0–63 OFF and 64–127 ON. `DIST_LOOP_CC` defaults
to 85. No loop state is invented before a command arrives.

On **pfb4-1**, double-tap the fourth/rightmost channel button (element 11) to
toggle CC85 between 127 (ON) and 0 (OFF). The second press must arrive within
300ms of a short first tap's release. A long shift hold does not arm this
gesture, and the button keeps its existing PO16 channel-4 shift behavior.
The next toggle uses the latest received CC85 value; if none has been received,
the first toggle enables looping. It sends one MIDI CC and directly notifies
the VSN1 monitor without relying on a MIDI return connection.

CC85 must also be mapped to the Loop parameter in the Disting preset; changing
Grid profiles does not edit the Disting's parameter mappings.

NOTE shows the last received or locally played note, not audio playback state.

Native internal/external MIDI reception supports channels 3 and 4 without echo.
PO16 direct monitor forwarding also supports both channels. UI refreshes are
coalesced at 80ms. The two envelope views have separate CC-value caches.

Clear → Load → Store **pfb4-1** and **New VSN1R** for this loop-button update.
The sample field is intentionally omitted.

The envelope release endpoint is pinned to the right edge of the axis.
The sustain hold fills unused horizontal space, while Attack, Decay and
Release keep independent widths. Zero Release drops vertically at that edge.
