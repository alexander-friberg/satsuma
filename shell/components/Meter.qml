import QtQuick
import qs.theme

// Read-only level bar (v2 spec §6 → Meter; #95): `meterHeight`, fully round, track
// `fillControl`, fill `meterFill`. No input. Used for battery health (#96).
Item {
    id: root

    // 0–1.
    property real value: 0

    implicitWidth: Theme.cardWidth - 2 * Theme.cardPadding
    implicitHeight: Theme.meterHeight

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusPill(height)
        color: Theme.fillControl
    }

    Rectangle {
        height: parent.height
        width: Math.max(0, Math.min(1, root.value)) * parent.width
        radius: Theme.radiusPill(height)
        color: Theme.meterFill

        Behavior on width {
            NumberAnimation { duration: Theme.durFast; easing.type: Theme.easeExit }
        }
    }
}
