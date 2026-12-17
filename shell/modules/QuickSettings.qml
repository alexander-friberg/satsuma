pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Active bar, quick-settings pill (bar-active.md → Interactions, design doc §3.3):
// Bluetooth, Wi-Fi, volume, brightness, each centred in a quarter of the pill.
// Click: Bluetooth / Wi-Fi on/off, mute, night mode. Scroll on volume / brightness:
// ±`scrollStep` per wheel notch (smaller deltas add up). Right-click: opens that
// icon's card above the pill (again: closes it); the icon gets the pressed ring while
// its card is open (#23). Icons show the state: off, muted, night.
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

    // Which quarter of the pill an x position falls in.
    function kindAt(x: real): string {
        return root.kinds[Math.max(0, Math.min(root.kinds.length - 1, Math.floor(x / (root.width / root.kinds.length))))];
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

    size: "wide"
    onScrim: true

    onClicked: root.toggle(root.kindAt(root.pointerX))
    onRightClicked: {
        const kind = root.kindAt(root.pointerX);
        if (ShellState.card === kind) {
            ShellState.closeCard();
            return;
        }
        // Cards centre on the pill (context-volume-card.md), in screen coordinates.
        const p = root.mapToItem(root.screenSpace, root.width / 2, 0);
        ShellState.openCard(kind, p.x, p.y);
    }
    onScrolled: delta => root.wheelBy(root.kindAt(root.pointerX), delta)

    Row {
        spacing: root.width / root.kinds.length - Theme.iconPill

        Repeater {
            model: root.kinds

            Item {
                id: slot

                required property string modelData

                width: Theme.iconPill
                height: Theme.iconPill

                PressedRing {
                    anchors.centerIn: parent
                    visible: ShellState.card === slot.modelData
                }

                Icon {
                    anchors.fill: parent
                    name: root.glyph(slot.modelData, root.isOn(slot.modelData))
                    size: Theme.iconPill
                }
            }
        }
    }
}
