import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

// Inactive state, bottom-left (bar-inactive.md → Compact status): clock `HH:mm`,
// small battery (hidden without one), Wi-Fi signal (hidden without Wi-Fi hardware,
// crossed out when off or disconnected). Items `statusGap` apart, centered on the
// battery's middle line.
Row {
    id: root

    spacing: Theme.statusGap

    // Lucide glyph for the Wi-Fi state (pure, for tests).
    function wifiGlyph(enabled: bool, connected: bool, strength: real): string {
        return !enabled || !connected ? "wifi-off"
             : strength >= 0.75 ? "wifi"
             : strength >= 0.5 ? "wifi-high"
             : strength >= 0.25 ? "wifi-low"
             : "wifi-zero";
    }

    // Active state: the overlay takes over (#20). Battery and Wi-Fi fade out
    // (durFast, easeExit) and back in (easeEnter).
    states: State {
        name: "away"
        when: ShellState.active
        PropertyChanges {
            battery.opacity: 0
            charging.opacity: 0
            wifiIcon.opacity: 0
        }
    }
    transitions: [
        Transition {
            to: "away"
            NumberAnimation { property: "opacity"; duration: Theme.durFast; easing.type: Theme.easeExit }
        },
        Transition {
            from: "away"
            NumberAnimation { property: "opacity"; duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
        }
    ]

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    // Hidden while the overlay is up: its clock starts here and moves to the centre.
    Text {
        anchors.verticalCenter: parent.verticalCenter
        opacity: ShellState.overlayUp ? 0 : 1
        text: Qt.formatTime(clock.date, "HH:mm")
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontClockSmall
    }

    BatteryGlyph {
        id: battery

        anchors.verticalCenter: parent.verticalCenter
        visible: Battery.present
        level: Battery.level
        low: Battery.low
    }

    // Charging: a bolt after the battery (battery-charging, bar-inactive.md).
    Icon {
        id: charging

        anchors.verticalCenter: parent.verticalCenter
        visible: Battery.present && Battery.charging
        name: "zap"
        size: Theme.batterySmallHeight
    }

    Icon {
        id: wifiIcon

        anchors.verticalCenter: parent.verticalCenter
        visible: Wifi.available
        name: root.wifiGlyph(Wifi.enabled, Wifi.current !== null, Wifi.current ? Wifi.current.strength : 0)
        size: Theme.iconBar
    }
}
