# cards.png — every card the shell opens

![cards](cards.png)

All cards use `Card.qml` ([components.md](components.md)): `surface` fill, `outline`,
`stroke` 3 (#87), `radiusCard` 20, width `cardWidth` 404, title (`fontTitle` 32), 1 px white
divider, body. Elements inside follow the **inner radius rule**
([components-extended.md](components-extended.md)). Values: [tokens.md](tokens.md).

The values in the mockup (62%, 312 cycles, network names…) are sample data.

## Title row

- Default: title left, close `x` right (outline color, `iconCard`).
- **Toggle cards** (Wi-Fi, Bluetooth): the master on/off **compact switch** replaces
  the `x`. These cards close by clicking outside or `Esc`, like every card.
- **App launcher card:** the search field takes the title's place (see
  context-launcher.md).

## Cards

| Card | Opened by | Body |
|---|---|---|
| **Notifications** | Click on mail pill | Notification items (newest first, scrolls after ~5), "Clear all" compact button bottom-right. |
| **Notifications, empty** | Same, with nothing unread | Centered mail glyph (outline color, 52) and "All caught up" in `textMuted`. |
| **Volume** | Right-click on volume icon | Compact slider with value; "Mute" row with compact switch (OFF = red); "Output" label then audio outputs as list rows, the active one selected. Click a row to switch output. |
| **Brightness** | Right-click on brightness icon | Compact slider; "Night mode" row with compact switch; **warmth slider** (moon icon) shown only while night mode is on: it appears with `durNormal`, `easeEnter`, and collapses with `easeExit`. |
| **Power** | Click on power pill | Five list rows: Lock, Log out, Suspend, Reboot, Shut down. **Each acts immediately on click, with no confirmation.** Keyboard focus starts on Lock. |
| **Wi-Fi** | Right-click on Wi-Fi icon | Master switch in title row. Networks as list rows: connected one selected with "connected", known ones "saved", secured ones show a lock. Signal strength is shown by the wifi glyph's arcs. Click a row to connect. |
| **Bluetooth** | Right-click on Bluetooth icon | Master switch in title row. Devices as list rows with a fitting glyph and "connected" / "paired". Click a row to connect/disconnect. |
| **Battery** | Click on the battery (active bar) | See below. |

## Battery card

1. **Charge:** large battery glyph in the bar style (white outline, 4 segments, nub).
   Segments fill in quarters, rounded to the nearest, at least one above 0% (#75). Next to it, percentage (`fontTitle`) and time left or
   time to full (`textMuted`). Charging shows `battery-charging` style; under 15%,
   segments use `batteryLow`.
2. **Health:** "Health" and percentage (full capacity ÷ design capacity), a read-only
   meter, then "Capacity: current / design Wh" and "Charge cycles". **Hide the cycles
   row when the hardware doesn't report it.**
3. **Power profile:** three profile tiles, Saver / Balanced / Performance. Click to
   switch. Backed by `power-profiles-daemon`.

The whole card is hidden (and the battery not clickable) on machines without a battery.

## Placement

A card opens above the element that opened it, 24 px above the bar pills,
horizontally centered on that element but kept at least `marginX` from the screen
edges. See [context-volume-card.md](context-volume-card.md).
