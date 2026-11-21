# Current module layout

Positions relative to PO16:

| Profile | X | Y |
| --- | ---: | ---: |
| updated po16 | 0 | 0 |
| New VSN1R | 0 | -1 |
| pfb4 - 2 | -1 | -1 |
| pfb4-1 | -2 | -1 |

The PBF4s sit left of VSN1, and PO16 sits above VSN1.

PO16 shift/alternate messages now broadcast with a `PO16` profile guard.
PBF4 mode messages use explicit `PFB4_1`/`PFB4_2` guards. PO16 monitor updates
use the existing `VSN1` guard, and PO16 saver notifications reach both PBF4s
through their profile guards. They no longer rely on the old straight-row
relative offsets. Each receiver handles only messages intended for its profile.
Group wake and manual screensaver commands remain position independent.

Clear → Load → Store **updated po16**, **pfb4-1**, and **pfb4 - 2** to apply the
layout update. Keep the matching **New VSN1R** monitor/screensaver profile.

The integration test connects the three controller environments and a VSN1
receiver, executes the actual immediate-send payloads, and checks both groups'
shift controls, channel-3/4 monitors, CC85 loop indication, and group wake.
Run `tools/run_tests.cjs` with Fengari available; `GRID_FENGARI` can name an
external installation of the package.

## Accessible bank switch

The PO16's bottom utility button is covered by VSN1 in this arrangement.
Press the **middle PBF4's bottom utility/page button** to toggle the PO16
between **channels 1–4** and **channels 5–8**. This calls the existing PO16 bank
function, so channel colors, cached CC LEDs and catch-before-send behavior
update exactly as they do from the original PO16 button. The left PBF4's
utility button still starts the group screensaver.
