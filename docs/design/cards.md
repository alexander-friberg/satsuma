# cards.png — every card the shell opens

![cards](cards.png)

All cards use `Card.qml` ([components.md](components.md)), in v2 since #95/#96:
frosted glass, hairline, `radiusCard` 16, width `cardWidth` 320, title 14 / 600,
separator, body. The v2 layouts are in the [v2 spec §7](v2/README.md) and
[v2/cards.png](v2/cards.png); this page is the reference for behaviour. Values:
[tokens.md](tokens.md).

The values in the mockup (62%, 312 cycles, network names…) are sample data.

## Title row

- Title left; then an optional trailing item ("Clear all" on notifications, the
  percentage on battery); then, on toggle cards, the master **toggle**; then the
  close `x` (`iconClose`, `textSecondary`) (v2, Alex #96 Q1). Every card also closes
  by clicking outside or `Esc`.
- **App launcher card:** the search field takes the title's place (see
  context-launcher.md).

## Cards

Body spacing (v2 cards.png, #96): controls `cardItemGap` 8 apart; a label + control
row (`Mute`) is `cardControlRowHeight` 28; a section separator has `cardSectionGap`
12 either side; a section label sits `cardLabelGap` 4 above its rows.

| Card | Opened by | Body |
|---|---|---|
| **Notifications** | Click on mail pill | "Clear all" text button in the title row (only while there are notifications). Notification tiles, newest first, scrolling after ~5. |
| **Notifications, empty** | Same, with nothing unread | Centred Lucide `bell` (`iconEmpty` 24, `textTertiary`) and "No notifications" (`fontBody`, `textSecondary`); `emptyStatePadding` 28 above and below. |
| **Sound** (v1 Volume) | Right-click on volume icon | Capsule slider with value; "Mute" row with a toggle; separator; `OUTPUT` label, then the outputs as plain-icon rows, the active one with a check. Click a row to switch output. |
| **Display** (v1 Brightness) | Right-click on brightness icon | Capsule slider (`sun`) with value; "Night mode" row with a toggle; the **warmth slider** (`moon`) with value, always shown, greyed out (`opacityDisabled`, fading `durFast`) while night mode is off (Alex, #96 Q2); the hint "Warmth shows only while night mode is on." (`fontCaption`, `textTertiary`). |
| **Power** | Click on power pill | Plain-icon rows Lock, Log out; a separator (`rowGroupGap` 6 either side); Suspend, Reboot, Shut down. **Each acts immediately on click, with no confirmation.** Keyboard focus starts on Lock and shows as the row's fill. |
| **Wi-Fi** | Right-click on Wi-Fi icon | Master toggle in the title row. `KNOWN NETWORK` over the connected network (green chip); `OTHER NETWORKS` over the rest (grey chips); just `NETWORKS` when none is connected (agent decision #96). Statuses "connecting…" / "saved"; a lock on every secured network. Signal strength in the chip's wifi glyph. Click a row to connect; a secured unknown network opens the password field under its row (#70). |
| **Bluetooth** | Right-click on Bluetooth icon | Master toggle in the title row. `DEVICES`, then devices as chip rows with a fitting glyph; connected = green chip and "connected". Click a row to connect/disconnect. |
| **Battery** | Click on the battery (active bar) | See below. |

Wi-Fi and Bluetooth with the radio off or nothing listed show the same empty state as
notifications, with their own glyph and text.

## Battery card

Title row: the percentage (`fontRow`, `textPrimary`) before the `x`.

1. **Charge:** the v2 battery glyph (`BatteryIcon.qml`: `batteryCard` 32 × 16
   outline, **one fill bar** proportional to the charge, nub; `batteryLow` under
   15%; while charging the bolt sits in it, `batteryCardBolt` 13, #114), then
   "3 h 40 min remaining" / "1 h 5 min to full" /
   "Fully charged" (`fontBody`, `textSecondary`).
2. Separator, **`HEALTH`:** "Maximum capacity" and its percentage (full capacity ÷
   design capacity), a `Meter` under it, then "Capacity current / design Wh" and
   "Cycles" (label `textSecondary`, value `textPrimary` right). **Hide the cycles
   line when the hardware doesn't report it**, and the whole section without health
   data.
3. Separator, **`POWER MODE`:** a segmented control, Saver / Balanced / Perform.
   Click to switch. Backed by `power-profiles-daemon`.

The whole card is hidden (and the battery not clickable) on machines without a battery.

## Placement

A card opens above the element that opened it, `cardOffset` 12 above the bar pills
(v2; 24 in v1), horizontally centred on that element but kept at least `marginX`
from the screen edges, the pills' own margin, so a clamped card lines up with the
power pill (v2 spec §7; `marginX` becomes v2's 32 with the active bar, #98). See [context-volume-card.md](context-volume-card.md).
