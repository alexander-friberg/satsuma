pragma ComponentBehavior: Bound

import QtQuick
import qs.theme

// Battery in the bar style (bar-inactive.md, cards.md → Battery): a rounded body
// with a `text` outline, charge segments inside, and a detached round nub on the
// right. Segments fill from the left, rounded to the nearest segment (78% → 3 of 4,
// as in cards.png), but at least one while there is any charge (Alex, #75). Low
// charge colors the segments `batteryLow`.
//
// Segments to fill for a charge level (pure, for tests).
Item {
    id: root

    // 0–1.
    property real level: 1
    property bool low: false
    property int segments: Theme.batterySegments

    implicitWidth: Theme.batterySmallWidth
    implicitHeight: Theme.batterySmallHeight

    readonly property real bodyWidth: root.width - Theme.batteryNubGap - Theme.batteryNubWidth
    function filledOf(level: real, segments: int): int {
        if (level <= 0)
            return 0;
        return Math.max(1, Math.min(segments, Math.round(level * segments)));
    }

    readonly property int filled: root.filledOf(root.level, root.segments)
    readonly property real segmentWidth: (root.bodyWidth - 2 * (Theme.batteryStroke + Theme.batteryInset)
                                          - (root.segments - 1) * Theme.batterySegmentGap) / root.segments

    Rectangle {
        width: root.bodyWidth
        height: root.height
        radius: Theme.batteryRadius
        color: "transparent" // no fill: the outline only
        border.width: Theme.batteryStroke
        border.color: Theme.text
    }

    Row {
        x: Theme.batteryStroke + Theme.batteryInset
        y: Theme.batteryStroke + Theme.batteryInset
        spacing: Theme.batterySegmentGap

        Repeater {
            model: root.segments

            Rectangle {
                required property int index

                width: root.segmentWidth
                height: root.height - 2 * (Theme.batteryStroke + Theme.batteryInset)
                radius: width / 2
                color: root.low ? Theme.batteryLow : Theme.batteryFill
                visible: index < root.filled
            }
        }
    }

    Rectangle {
        x: root.bodyWidth + Theme.batteryNubGap
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.batteryNubWidth
        height: Theme.batteryNubHeight
        radius: width / 2
        color: Theme.text
    }
}
