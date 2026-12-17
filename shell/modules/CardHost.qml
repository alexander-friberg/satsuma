pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

// The surface every bar card lives on (`satsuma-card`, design doc §3.4, cards.md →
// Placement). Above the overlay; input only over the card itself, so the bar's pills
// stay clickable and a click on empty space reaches the overlay, which closes the card.
// The card's bottom sits at ShellState.cardBottom, centred on ShellState.cardCentreX,
// clamped to `marginX`. One card at a time: switching plays the exit, then the enter,
// both at durFast (150 + 150 ≤ durMax).
// Bodies: notifications (#24), volume (#25), brightness (#26), Wi-Fi (#27),
// Bluetooth (#28), power (#29), battery (#30).
Scope {
    Variants {
        model: Quickshell.screens

        Scope {
            id: monitor

            required property ShellScreen modelData

            PanelWindow { // qmllint disable uncreatable-type
                id: host

                // The kind on the card now; lags ShellState.card while switching.
                property string shown: ""
                // Placement captured at open, so a card leaves from where it was.
                property real centreX: 0
                property real bottom: 0

                // Close the shown card if it differs, else open the requested one.
                function sync(): void {
                    if (card.isOpen) {
                        if (host.shown !== ShellState.card) {
                            // To another card: fast exit + fast enter (≤ durMax).
                            card.switching = ShellState.card !== "";
                            card.close(); // → onClosed → sync()
                        }
                        return;
                    }
                    if (ShellState.card === "") {
                        card.switching = false;
                        return;
                    }
                    host.shown = ShellState.card;
                    host.centreX = ShellState.cardCentreX;
                    host.bottom = ShellState.cardBottom;
                    card.open();
                    // Back to durNormal once the fast enter has finished.
                    resetSwitch.restart();
                }

                screen: monitor.modelData
                visible: Workspaces.isPrimary(monitor.modelData) && (ShellState.card !== "" || card.opacity > 0)
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore
                // Full screen in screen coordinates, over the bar's reserved strips (#83;
                // tokens.md → reservedTop). The lint types lack the `margins` group.
                margins.top: -Theme.reservedTop // qmllint disable missing-property
                margins.bottom: -Theme.reservedBottom // qmllint disable missing-property
                mask: Region { item: card }
                WlrLayershell.namespace: "satsuma-card"
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: ShellState.card !== "" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

                Timer {
                    id: resetSwitch

                    interval: Theme.durFast
                    onTriggered: card.switching = false
                }

                Component {
                    id: notificationsBody

                    NotificationCard {}
                }

                Component {
                    id: volumeBody

                    VolumeCard {}
                }

                Component {
                    id: brightnessBody

                    BrightnessCard {}
                }

                Component {
                    id: wifiBody

                    WifiCard {}
                }

                Component {
                    id: bluetoothBody

                    BluetoothCard {}
                }

                Component {
                    id: powerBody

                    PowerCard {}
                }

                Component {
                    id: batteryBody

                    BatteryCard {}
                }

                Connections {
                    target: ShellState
                    function onCardChanged(): void {
                        host.sync();
                    }
                }

                // A focus scope, so a body can take the keyboard (the power card starts on
                // Lock) while Esc still bubbles up to here.
                FocusScope {
                    anchors.fill: parent
                    focus: true
                    Keys.onEscapePressed: ShellState.closeCard()

                    Card {
                        id: card

                        x: Math.max(Theme.marginX, Math.min(parent.width - Theme.marginX - width, host.centreX - width / 2))
                        y: host.bottom - height
                        origin: Qt.point(host.centreX - x, height)
                        title: ({ notifications: "Notifications", power: "Power", battery: "Battery", bluetooth: "Bluetooth", wifi: "Wi-Fi", volume: "Volume", brightness: "Brightness" })[host.shown] ?? host.shown
                        // Toggle cards: the master switch replaces the x (cards.md).
                        titleControl: host.shown === "wifi" || host.shown === "bluetooth" ? "switch" : "close"
                        switchChecked: host.shown === "wifi" ? Wifi.enabled : host.shown === "bluetooth" && BluetoothState.enabled
                        switchEnabled: host.shown === "wifi" ? Wifi.available : host.shown !== "bluetooth" || BluetoothState.available
                        onToggled: {
                            if (host.shown === "wifi")
                                Wifi.setEnabled(!Wifi.enabled);
                            else if (host.shown === "bluetooth")
                                BluetoothState.setEnabled(!BluetoothState.enabled);
                        }
                        onCloseRequested: ShellState.closeCard()
                        onClosed: {
                            host.shown = "";
                            host.sync();
                        }

                        Loader {
                            focus: true
                            sourceComponent: ({ notifications: notificationsBody, volume: volumeBody, brightness: brightnessBody, wifi: wifiBody, bluetooth: bluetoothBody, power: powerBody, battery: batteryBody })[host.shown] ?? null
                        }
                    }
                }
            }
        }
    }
}
