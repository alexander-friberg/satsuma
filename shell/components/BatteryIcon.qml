import QtQuick
import qs.theme

// Battery glyph, v2 (spec §3 / §7, #96): a rounded outline with **one fill bar**
// inside, proportional to the charge, and a round nub on the right. Low charge
// colours the bar `batteryLow`. While charging, a solid bolt sits on the body's
// centre (#114): `onFill` where it covers the fill bar, `textPrimary` over the empty
// part. The geometry defaults to the battery card's tokens; another size (the bar's,
// #97) sets the properties.
Item {
    id: root

    // 0–1.
    property real level: 1
    property bool low: false
    property bool charging: false

    property real stroke: Theme.batteryCardStroke
    property real inset: Theme.batteryCardInset
    property real radius: Theme.batteryCardRadius
    property real nubWidth: Theme.batteryCardNubWidth
    property real nubHeight: Theme.batteryCardNubHeight
    property real nubGap: Theme.batteryCardNubGap
    property int boltSize: Theme.batteryCardBolt

    readonly property real bodyWidth: root.width - root.nubGap - root.nubWidth
    readonly property real fillSpace: root.bodyWidth - 2 * (root.stroke + root.inset)

    implicitWidth: Theme.batteryCardWidth + Theme.batteryCardNubGap + Theme.batteryCardNubWidth
    implicitHeight: Theme.batteryCardHeight

    Rectangle {
        width: root.bodyWidth
        height: root.height
        radius: root.radius
        color: "transparent" // no fill: the outline only
        border.width: root.stroke
        border.color: Theme.textPrimary
    }

    Rectangle {
        id: fill

        x: root.stroke + root.inset
        y: root.stroke + root.inset
        height: root.height - 2 * (root.stroke + root.inset)
        width: Math.max(0, Math.min(1, root.level)) * root.fillSpace
        visible: width > 0
        radius: Math.max(0, root.radius - root.inset)
        color: root.low ? Theme.batteryLow : Theme.textPrimary

        Behavior on width {
            NumberAnimation { duration: Theme.durFast; easing.type: Theme.easeExit }
        }
    }

    Rectangle {
        x: root.bodyWidth + root.nubGap
        anchors.verticalCenter: parent.verticalCenter
        width: root.nubWidth
        height: root.nubHeight
        radius: width / 2
        color: Theme.textPrimary
    }

    // The bolt, centred on the body, in two halves split at the fill bar's right edge
    // (it follows the fill's animation): dark on the fill, light beside it.
    Item {
        id: bolt

        readonly property real split: fill.visible ? fill.x + fill.width : 0
        readonly property real boltX: (root.bodyWidth - root.boltSize) / 2

        visible: root.charging
        width: root.bodyWidth
        height: root.height

        Item {
            width: Math.max(0, Math.min(bolt.split, bolt.width))
            height: bolt.height
            clip: true

            Icon {
                x: bolt.boltX
                anchors.verticalCenter: parent.verticalCenter
                name: "zap"
                size: root.boltSize
                filled: true
                strokeWidth: Theme.batteryBoltStroke
                color: Theme.onFill
            }
        }

        Item {
            x: Math.max(0, Math.min(bolt.split, bolt.width))
            width: bolt.width - x
            height: bolt.height
            clip: true

            Icon {
                x: bolt.boltX - parent.x
                anchors.verticalCenter: parent.verticalCenter
                name: "zap"
                size: root.boltSize
                filled: true
                strokeWidth: Theme.batteryBoltStroke
                color: Theme.textPrimary
            }
        }
    }
}
