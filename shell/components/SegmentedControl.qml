pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import qs.theme

// Segmented control (v2 spec §6 → Segmented control; replaces v1's profile tiles,
// #95): a `segmentedHeight` track (`radiusSegmentTrack`, `segmentedPadding`,
// `fillHover`) with equal segments. The selected one is a `fillSelected` plate
// (`radiusSegment`, a small shadow) that slides between segments (durFast,
// easeEnter). Labels `fontBody` 500, `textPrimary`; unselected ones at
// `opacityUnselected`.
//
// Controlled: the owner sets `currentIndex`; a click emits `selected(index)`.
Item {
    id: root

    // Segment labels, left → right.
    property var labels: []
    property int currentIndex: -1

    signal selected(int index)

    readonly property real segmentWidth: labels.length > 0
        ? (width - 2 * Theme.segmentedPadding) / labels.length : 0

    implicitWidth: Theme.cardWidth - 2 * Theme.cardPadding
    implicitHeight: Theme.segmentedHeight
    opacity: root.enabled ? 1 : Theme.opacityDisabled

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusSegmentTrack
        color: Theme.fillHover
    }

    // The selection plate.
    Item {
        id: plate

        visible: root.currentIndex >= 0
        x: Theme.segmentedPadding + Math.max(0, root.currentIndex) * root.segmentWidth
        y: Theme.segmentedPadding
        width: root.segmentWidth
        height: root.height - 2 * Theme.segmentedPadding

        // Moving into place: easeEnter.
        Behavior on x {
            NumberAnimation { duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
        }

        RectangularShadow {
            anchors.fill: parent
            offset.y: Theme.segmentShadowY
            blur: Theme.segmentShadowBlur
            radius: Theme.radiusSegment
            color: Theme.segmentShadowColor
        }

        Rectangle {
            anchors.fill: parent
            radius: Theme.radiusSegment
            color: Theme.fillSelected
        }
    }

    Repeater {
        model: root.labels

        Item {
            id: segment

            required property string modelData
            required property int index

            x: Theme.segmentedPadding + segment.index * root.segmentWidth
            y: Theme.segmentedPadding
            width: root.segmentWidth
            height: root.height - 2 * Theme.segmentedPadding

            Text {
                anchors.centerIn: parent
                text: segment.modelData
                color: Theme.textPrimary
                opacity: segment.index === root.currentIndex ? 1 : Theme.opacityUnselected
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontBody
                font.weight: Theme.fontWeightMedium

                Behavior on opacity {
                    NumberAnimation { duration: Theme.durFast; easing.type: Theme.easeExit }
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.selected(segment.index)
            }
        }
    }
}
