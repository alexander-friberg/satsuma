pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Active bar, quick-settings pill (bar-active.md → Interactions, design doc §3.3;
// v2 spec §4, #98): four segments `quickSegmentWidth` × `quickSegmentHeight`,
// `quickPadding` inside the pill: Bluetooth, Wi-Fi, volume, brightness. Click:
// Bluetooth / Wi-Fi on/off, mute, night mode. Scroll on volume / brightness:
// ±`scrollStep` per wheel notch (smaller deltas add up). Right-click: opens that
// segment's card above it (again: closes it). A segment hovered, pressed or whose
// card is open shows `fillPressed` (radius `radiusQuickSegment`; replaces v1's
// pressed ring). Icons show the state: off, muted, night.
Pill {
    id: root

    // A screen-sized item: cards are placed in screen coordinates (CardHost).
    required property Item screenSpace

    readonly property var kinds: ["bluetooth", "wifi", "volume", "brightness"]
    // Wheel notches arrive in angleDelta units of 120 (Qt's QWheelEvent).
    readonly property int notch: 120
    property real wheelRest: 0

    // Lucide glyph per kind (pure, for tests).
    function glyph(kind: string, on: bool): string {
        return kind === "bluetooth" ? (on ? "bluetooth" : "bluetooth-off")
             : kind === "wifi" ? (on ? "wifi" : "wifi-off")
             : kind === "volume" ? (on ? "volume-2" : "volume-x")
             : (on ? "sun" : "moon");
    }

    // "On" in the glyph's sense: enabled, not muted, not night mode.
    function isOn(kind: string): bool {
        return kind === "bluetooth" ? BluetoothState.enabled
             : kind === "wifi" ? Wifi.enabled
             : kind === "volume" ? !Audio.muted
             : !Brightness.nightMode;
    }

    // Which segment an x position in the pill falls in (the padding counts for the
    // nearest one).
    function kindAt(x: real): string {
        return root.kinds[Math.max(0, Math.min(root.kinds.length - 1, Math.floor((x - Theme.quickPadding) / Theme.quickSegmentWidth)))];
    }

    // A segment's centre, in this pill (cards open centred on it).
    function centreOf(kind: string): real {
        return Theme.quickPadding + (root.kinds.indexOf(kind) + 0.5) * Theme.quickSegmentWidth;
    }

    function toggle(kind: string): void {
        if (kind === "bluetooth")
            BluetoothState.setEnabled(!BluetoothState.enabled);
        else if (kind === "wifi")
            Wifi.setEnabled(!Wifi.enabled);
        else if (kind === "volume")
            Audio.toggleMute();
        else
            Brightness.toggleNightMode();
    }

    function wheelBy(kind: string, delta: real): void {
        if (kind !== "volume" && kind !== "brightness")
            return;
        root.wheelRest += delta;
        const steps = Math.trunc(root.wheelRest / root.notch);
        if (steps === 0)
            return;
        root.wheelRest -= steps * root.notch;
        if (kind === "volume")
            Audio.setVolume(Audio.volume + steps * Theme.scrollStep);
        else
            Brightness.setLevel(Brightness.level + steps * Theme.scrollStep);
    }

    implicitWidth: Theme.pillQuickWidth

    onClicked: root.toggle(root.kindAt(root.pointerX))
    onRightClicked: {
        const kind = root.kindAt(root.pointerX);
        if (ShellState.card === kind) {
            ShellState.closeCard();
            return;
        }
        // Cards centre on their segment (v2 spec §7), in screen coordinates.
        const p = root.mapToItem(root.screenSpace, root.centreOf(kind), 0);
        ShellState.openCard(kind, p.x, p.y);
    }
    onScrolled: delta => root.wheelBy(root.kindAt(root.pointerX), delta)

    Row {
        spacing: 0

        Repeater {
            model: root.kinds

            Item {
                id: slot

                required property string modelData

                readonly property bool lit: ShellState.card === slot.modelData
                    || (root.hovered && root.kindAt(root.pointerX) === slot.modelData)

                width: Theme.quickSegmentWidth
                height: Theme.quickSegmentHeight

                HighlightPlate {
                    anchors.fill: parent
                    radius: Theme.radiusQuickSegment
                    lit: slot.lit
                }

                Icon {
                    anchors.centerIn: parent
                    name: root.glyph(slot.modelData, root.isOn(slot.modelData))
                    size: Theme.iconPill
                    strokeWidth: Theme.lucideStroke(Theme.pillIconStroke, Theme.iconPill)
                    color: Theme.textPrimary
                }
            }
        }
    }
}
