# MIDI feedback and pickup

Load and Store all three local profiles: **updated po16**, **pfb4-1**, and
**pfb4 - 2**. Each profile bundles its controller library and `pickup.lua`.

Pots and faders display the last observed value of their currently assigned
MIDI channel/CC. A differing incoming CC re-arms pickup. Moving the control
sends nothing until it reaches within one CC step of, or crosses, that target.
Once caught, the control follows normally. Identical echoes do not re-arm it.

The PO16 bank toggle changes assignments inside the same running Lua program.
Each channel/CC has separate memory, including normal, shifted and alternate
assignments. Switching bank/shift/control mode restores the destination value's
LED and re-arms pickup. Remote shift assignments are detected within 40 ms.
The two PBF4s keep their existing button gestures and alternate mappings.
The old alternate-mode fader catch-at-zero rule is replaced by pickup of the
actual stored/received value.

The LED intensity displays the destination value, rather than the physical
position while waiting to catch. Existing screensavers can temporarily replace
the LEDs; activity restores feedback. Pot element 0's unused timer polls the
assignments without replacing the button gesture or System screensaver timers.

## Feedback routing

Changes made on the Octatrack can only be tracked if those MIDI CC messages
reach Grid. Internal Grid traffic is enabled, and MIDI voice receive handling
is also enabled for externally delivered messages. Grid emits no MIDI in response
to received feedback. This does not configure the Octatrack or FH-2's routing.

If Grid reaches the FH-2 over USB, ensure the Octatrack's CC messages are
forwarded to the Grid-facing USB connection; a one-way Grid-to-FH-2 path cannot
report changes made elsewhere. Test by changing a value on the Octatrack while
leaving the Grid control untouched: its LED should update first.

A destination never received or sent in this Lua session has no known value.
Its LED is dark and its first movement initializes it. The cache resets on power
cycle or a true Grid page load that restarts Lua; the PO16 bank toggle does
not reset it. No on-device files are written for the cache.

## Hardware check

1. Receive CC value 100 on an assigned channel/CC; LED shows 100.
2. Move the physical control below 100: no outgoing CC until reaching/crossing 100.
3. Change the value remotely: the LED changes and pickup re-arms.
4. Store different normal/shifted/bank values, switch assignments, and repeat.
