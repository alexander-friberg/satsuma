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

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: Qt.formatTime(clock.date, "HH:mm")
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontClockSmall
    }

    BatteryGlyph {
        anchors.verticalCenter: parent.verticalCenter
        visible: Battery.present
        level: Battery.level
        low: Battery.low
    }

    // Charging: a bolt after the battery (battery-charging, bar-inactive.md).
    Icon {
        anchors.verticalCenter: parent.verticalCenter
        visible: Battery.present && Battery.charging
        name: "zap"
        size: Theme.batterySmallHeight
    }

    Icon {
        anchors.verticalCenter: parent.verticalCenter
        visible: Wifi.available
        name: root.wifiGlyph(Wifi.enabled, Wifi.current !== null, Wifi.current ? Wifi.current.strength : 0)
        size: Theme.iconBar
    }
}
