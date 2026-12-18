import QtQuick
import qs.theme

// Round icon chip (v2 spec §6 → Icon chip; #95): `chipSize` circle in
// `fillControl` (active: `accent`) with a Lucide icon `iconChip` in `textPrimary`
// (active: `textOnAccent`, #125).
// List rows use it for networks and devices; outputs and actions use a plain icon.
Rectangle {
    id: root

    property string icon
    property bool active: false

    implicitWidth: Theme.chipSize
    implicitHeight: Theme.chipSize
    radius: width / 2
    color: root.active ? Theme.accent : Theme.fillControl

    // Crossfade when a network or device connects (a fade: easeExit).
    Behavior on color {
        ColorAnimation { duration: Theme.durFast; easing.type: Theme.easeExit }
    }

    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: Theme.iconChip
        color: root.active ? Theme.textOnAccent : Theme.textPrimary

        // Crossfades with the chip.
        Behavior on color {
            ColorAnimation { duration: Theme.durFast; easing.type: Theme.easeExit }
        }
    }
}
