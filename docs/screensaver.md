# Coordinated Grid screensaver

Load and Store **New VSN1R**, **updated po16**, **pfb4-1**, and **pfb4 - 2**.

The VSN1 enters its screensaver after ten minutes without activity in keyboard
or Plaits-monitor mode. Its LCD shows a sea of small blinking colored dots on black.
It first displays a completely black frame before the dots appear. Every
subsequent frame clears the entire background before drawing dots, so lines
from the preceding keyboard or monitor cannot remain. Its pads, selector
buttons and endless LEDs keep the other modules' random blink/burst pattern. It remains silent and does not interrupt Orbit or held
keyboard notes. Waking restores the selected screen and performance LED states.

Physical activity on any module sends a guarded, position-independent Grid
wake notification. Receivers restore locally and do not forward it, avoiding
notification loops. Incoming MIDI feedback and screensaver timer ticks do not
broadcast wake messages. Pickup remains active when normal LEDs return.

The first PBF4's existing utility-button preview now starts the screensaver
through the same guarded group interface, including the VSN1 animation.

The default is 72 dots, each two to four pixels wide, with independent on/off
times and colors. The maximum is 88 dots; even all illuminated at once uses
only 1,699 queued bytes including full background clear and swap. The first
black-only frame uses 27 bytes. Animation and LED timing remain 100ms.

Open **System → Setup** for **Blinking dots** and **Dot brightness**, then
Store. Tests check the entry blackout, full clear as the first command of every
frame, dot sizes and bounds, command budget, color changes, LED blinking,
MIDI silence and peer wake without loops. Hardware appearance still needs checking.
