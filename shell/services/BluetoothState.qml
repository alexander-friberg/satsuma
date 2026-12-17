pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth

// Bluetooth adapter and devices (design doc §3.3: click toggles Bluetooth;
// cards.md → Bluetooth card). Data only: no visuals. BlueZ through
// Quickshell.Bluetooth. Named BluetoothState so it doesn't shadow Quickshell's
// `Bluetooth` singleton.
//
// Without an adapter `available` is false, the list is empty and nothing errors.
// Pairing new devices is out of scope: the list holds paired or connected devices.
Singleton {
    id: root

    // Through a `var`, as in Battery.qml: the module's type info hides
    // BluetoothAdapter from qmllint.
    readonly property var bluez: Bluetooth
    readonly property var adapter: root.bluez.defaultAdapter
    readonly property bool available: root.adapter !== null
    readonly property bool enabled: root.available && root.adapter.enabled

    // { address, name, kind, connected, paired }, connected first, then by name.
    // `kind` is for the card's glyph: "headphones", "speaker", "keyboard", "mouse",
    // "phone", "computer" or "other".
    readonly property var deviceModel: root.available ? root.adapter.devices : null
    readonly property var devices: root.deviceModel ? root.listOf(root.deviceModel.values) : []

    // Lucide glyph for a device kind (cards.md → Bluetooth: "a fitting glyph").
    // Pure, for tests.
    function glyphOf(kind: string): string {
        return kind === "phone" ? "smartphone"
             : kind === "computer" ? "laptop"
             : kind === "other" ? "bluetooth"
             : kind; // headphones, speaker, keyboard, mouse
    }

    // Freedesktop icon name (BlueZ's device class) → kind. Pure, for tests.
    function kindOf(icon: string): string {
        return icon.startsWith("audio-head") ? "headphones"
             : icon.startsWith("audio") ? "speaker"
             : icon === "input-keyboard" ? "keyboard"
             : icon === "input-mouse" || icon === "input-tablet" ? "mouse"
             : icon === "phone" ? "phone"
             : icon === "computer" ? "computer"
             : "other";
    }

    // Pure, for tests: anything with address, name, icon, connected, paired.
    function listOf(devs: var): var {
        return devs
            .filter(d => d.paired || d.connected)
            .map(d => ({
                address: d.address,
                name: d.name || d.address,
                kind: root.kindOf(d.icon || ""),
                connected: d.connected,
                paired: d.paired
            }))
            .sort((a, b) => (b.connected - a.connected) || a.name.localeCompare(b.name));
    }

    function setEnabled(on: bool): void {
        if (root.available)
            root.adapter.enabled = on;
    }

    // Connect if disconnected, disconnect if connected (a row click).
    function toggle(address: string): void {
        if (!root.deviceModel)
            return;
        const d = root.deviceModel.values.find(d => d.address === address);
        if (!d)
            return;
        if (d.connected)
            d.disconnect();
        else
            d.connect();
    }
}
