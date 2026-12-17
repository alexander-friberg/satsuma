# overview.png — full mockup sheet

![overview](overview.png)

The composite sheet: the active bar (top-left), the inactive bar (top-right) and the
component sheet (bottom-left), all on one canvas. It's for seeing the whole design
at a glance. **Don't measure from it**: it is downscaled (3880 × 1879 holding two
1920-wide screens) and values read from it are a little off.

| Region | Detailed file |
|---|---|
| Top-left: active state | [bar-active.md](bar-active.md) / `bar-active.png` |
| Top-right: inactive state | [bar-inactive.md](bar-inactive.md) / `bar-inactive.png` |
| Bottom-left: components | [components.md](components.md) / `components.png` |

Added later (not on this sheet):

| File | Content |
|---|---|
| [components-extended.md](components-extended.md) | Slider, badge, search field, list row, notification tile, meter, segmented control |
| [cards.md](cards.md) | Every card: notifications, volume, brightness, power, Wi-Fi, Bluetooth, battery |
| [context-volume-card.md](context-volume-card.md) | A card open over the active bar |
| [context-launcher.md](context-launcher.md) | App launcher card |

All colors, sizes and timings: [tokens.md](tokens.md).

## Known differences between the mockups and the decided design

| Mockup shows | Decided | Why |
|---|---|---|
| Cream (`#ccc6a5`) frame in the inactive state | `outline` grey `#909090` | Rule 1.2: one outline color. |
| A proportional font (Inter-like) | JetBrains Mono Nerd Font | Chosen font; sizes kept, re-check visually. |
| Always 4 workspace dots | Dots for occupied + active workspaces | Decided behavior. |
| Compact pills drawn fully round inside the example card | Elements inside cards use `radiusCard` 20 | Inner radius rule, components-extended.md. |
