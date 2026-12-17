import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

// Inactive state, bottom-left (v2 spec §3, #97): clock `HH:mm` (`fontClockSmall`
// 15 / 500), the battery glyph (hidden without one), a bolt while charging, Wi-Fi
// (hidden without Wi-Fi hardware, crossed out when off or disconnected), all
// `iconStatus` 15. Items `statusGap` apart, centred in the `statusHeight` row that
// lines up with the active pills. Everything casts `shadowText` (no scrim).
//
// The clock and the battery are slots: the bar (BarScene) draws them, because they
// move into the active bar (#86). This Row lays them out and draws the bolt and
// Wi-Fi, which fade out while active.
Row {
    id: root

    // The active state is open on this monitor.
    property bool active: false
    // Where the bar draws the compact clock and the battery.
    readonly property alias clockSlot: clockSlot
    readonly property alias batterySlot: batterySlot

    spacing: Theme.statusGap

    // Lucide glyph for the Wi-Fi state (pure, for tests).
    function wifiGlyph(enabled: bool, connected: bool, strength: real): string {
        return !enabled || !connected ? "wifi-off" : Wifi.strengthGlyph(strength);
    }

    // Active state: the bolt and Wi-Fi fade out (durNormal, easeExit) and back in
    // (durClose, easeEnter) with the pills (v2 spec §5); Wi-Fi lives in quick
    // settings there.
    states: State {
        name: "away"
        when: root.active
        PropertyChanges {
            charging.opacity: 0
            wifiIcon.opacity: 0
        }
    }
    transitions: [
        Transition {
            to: "away"
            NumberAnimation { property: "opacity"; duration: Theme.durNormal; easing.type: Theme.easeExit }
        },
        Transition {
            from: "away"
            NumberAnimation { property: "opacity"; duration: Theme.durClose; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
        }
    ]

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    // Slot only (sized by the compact clock's text): the bar draws the clock.
    Text {
        id: clockSlot

        anchors.verticalCenter: parent.verticalCenter
        opacity: 0
        text: Qt.formatTime(clock.date, "HH:mm")
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontClockSmall
        font.weight: Theme.fontWeightMedium
    }

    // Slot only: the bar draws the battery. Hidden without a battery.
    Item {
        id: batterySlot

        anchors.verticalCenter: parent.verticalCenter
        visible: Battery.present
        width: Theme.batteryBarWidth + Theme.batteryBarNubGap + Theme.batteryBarNubWidth
        height: Theme.batteryBarHeight
    }

    // Charging: a bolt after the battery (battery-charging, bar-inactive.md).
    Icon {
        id: charging

        anchors.verticalCenter: parent.verticalCenter
        visible: Battery.present && Battery.charging
        name: "zap"
        size: Theme.iconStatus
        layer.enabled: true
        layer.effect: TextShadow {}
    }

    Icon {
        id: wifiIcon

        anchors.verticalCenter: parent.verticalCenter
        visible: Wifi.available
        name: root.wifiGlyph(Wifi.enabled, Wifi.current !== null, Wifi.current ? Wifi.current.strength : 0)
        size: Theme.iconStatus
        layer.enabled: true
        layer.effect: TextShadow {}
    }
}
