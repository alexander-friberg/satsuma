pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Networking

// Wi-Fi radio, connection and nearby networks (design doc §3.3: click toggles
// Wi-Fi; cards.md → Wi-Fi card). Data only: no visuals. NetworkManager through
// Quickshell.Networking.
//
// Without Wi-Fi hardware `available` is false, the list is empty and nothing
// errors. Connecting to a secured network that isn't saved needs a password
// prompt, which is out of scope here: `connectTo` returns false for it.
Singleton {
    id: root

    // Through a `var`, as in Battery.qml: qmllint can't see ObjectModel.values here.
    readonly property var deviceModel: Networking.devices
    readonly property var device: root.wifiDevice(root.deviceModel.values)
    readonly property bool available: root.device !== null

    readonly property bool enabled: root.available && Networking.wifiEnabled
    // The network list: { name, strength (0–1), secured, known, connected },
    // connected first, then saved, then by strength. Hidden networks (no name)
    // are left out.
    readonly property var networkModel: root.available ? root.device.networks : null
    readonly property var networks: root.networkModel ? root.listOf(root.networkModel.values) : []
    readonly property var current: root.networks.find(n => n.connected) ?? null

    // Lucide glyph for a signal strength (0–1): the wifi glyph's arcs show it
    // (cards.md → Wi-Fi). Pure, for tests.
    function strengthGlyph(strength: real): string {
        return strength >= 0.75 ? "wifi"
             : strength >= 0.5 ? "wifi-high"
             : strength >= 0.25 ? "wifi-low"
             : "wifi-zero";
    }

    // The first Wi-Fi device, or null. Pure, for tests.
    function wifiDevice(devices: var): var {
        return devices.find(d => d.type === DeviceType.Wifi) ?? null;
    }

    function isSecured(security: int): bool {
        return security !== WifiSecurityType.Open && security !== WifiSecurityType.Owe;
    }

    // Pure, for tests: anything with name, signalStrength, security, known,
    // connected.
    function listOf(nets: var): var {
        return nets
            .filter(n => n.name !== "")
            .map(n => ({
                name: n.name,
                strength: n.signalStrength,
                secured: root.isSecured(n.security),
                known: n.known,
                connected: n.connected
            }))
            .sort((a, b) => (b.connected - a.connected) || (b.known - a.known)
                            || (b.strength - a.strength));
    }

    function setEnabled(on: bool): void {
        if (root.available)
            Networking.wifiEnabled = on;
    }

    // Keep scanning while a card shows the list (scans cost power).
    function setScanning(on: bool): void {
        if (root.available)
            root.device.scannerEnabled = on;
    }

    // Connect to a saved or open network by name. Returns false when that needs a
    // password (secured, not saved) or the network isn't in range.
    function connectTo(name: string): bool {
        if (!root.networkModel)
            return false;
        const n = root.networkModel.values.find(n => n.name === name);
        if (!n || (!n.known && root.isSecured(n.security)))
            return false;
        n.connect();
        return true;
    }

    // Joining a secured network with a password (#70): the network being joined, and
    // why the last attempt failed ("" = none). Cleared once it connects.
    property string joining: ""
    property string joinFailed: ""
    property string joinFailure: ""

    function connectWithPassword(name: string, psk: string): bool {
        if (!root.networkModel || psk === "")
            return false;
        const n = root.networkModel.values.find(n => n.name === name);
        if (!n)
            return false;
        root.joinFailed = "";
        root.joining = name;
        n.connectWithPsk(psk);
        return true;
    }

    // Failure text for the password field (pure, for tests).
    function failureText(reason: int): string {
        return reason === ConnectionFailReason.WifiNetworkLost ? "Network lost"
             : reason === ConnectionFailReason.Unknown ? "Couldn't connect"
             : "Wrong password"; // no secrets, auth timeout, client failed / disconnected
    }

    onCurrentChanged: {
        if (root.current && root.current.name === root.joining)
            root.joining = "";
    }

    // Every network's failures; only the one being joined counts.
    Instantiator {
        model: root.networkModel
        delegate: Connections {
            id: watch

            required property var modelData

            target: watch.modelData
            function onConnectionFailed(reason: int): void {
                if (watch.modelData.name !== root.joining)
                    return;
                root.joinFailure = root.failureText(reason);
                root.joinFailed = root.joining;
                root.joining = "";
            }
        }
    }

    function disconnect(): void {
        if (root.available)
            root.device.disconnect();
    }
}
