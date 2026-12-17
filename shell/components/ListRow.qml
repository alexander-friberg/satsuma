import QtQuick
import qs.theme

// One row of a list (v2 spec §6 → List row; #95): optional icon (plain, or in an
// icon chip) · label · optional status · optional trailing element · optional
// check. `rowHeight`, `rowPadding` left and right, `radiusRow`, items `rowGap`
// apart. No outlines: hover `fillHover`, pressed `fillControl` (durFast).
//
// Trailing element: put it inside the row, e.g. `ListRow { Toggle {} }`.
Item {
    id: root

    property string icon
    property string label
    property string status
    // The icon in an IconChip (networks, devices); `chipActive` = connected.
    property bool chip: false
    property bool chipActive: false
    // The selected row of a choice (the sound output): a check at the right end.
    property bool checked: false
    // The launcher's result row (v2 spec §8, #99): `resultRowHeight` 40, radius
    // `radiusResultRow`, items `resultRowGap` apart, the icon in an AppChip, the
    // label `fontEmphasis`, the status (the app's kind) in `textTertiary`. While
    // `selected` the label is `fontWeightMedium` and a `↵` hint ends the row.
    property bool result: false
    property bool selected: false
    // Inside a Card body: the row draws past `cardPadding` to `rowCardInset` from
    // the card's edge, so its text lines up with the card title (v2 spec §6). Its
    // layout size stays the body's width.
    property bool inCard: false

    default property alias trailing: trailingSlot.data

    readonly property int gap: root.result ? Theme.resultRowGap : Theme.rowGap
    readonly property bool hovered: mouse.containsMouse
    readonly property bool pressed: mouse.pressed
    readonly property int bleed: inCard ? Theme.cardPadding - Theme.rowCardInset : 0

    signal clicked

    // Lets a test harness click without a pointer.
    function click(): void {
        root.clicked();
    }

    implicitWidth: Theme.cardWidth - 2 * Theme.cardPadding
    implicitHeight: root.result ? Theme.resultRowHeight : Theme.rowHeight

    Item {
        id: face

        anchors.fill: parent
        anchors.leftMargin: -root.bleed
        anchors.rightMargin: -root.bleed

        Rectangle {
            id: fill

            anchors.fill: parent
            radius: root.result ? Theme.radiusResultRow : Theme.radiusRow
            color: "transparent"

            states: [
                State {
                    name: "pressed"
                    when: root.pressed
                    PropertyChanges { fill.color: Theme.fillControl }
                },
                State {
                    name: "hovered"
                    when: root.hovered
                    PropertyChanges { fill.color: Theme.fillHover }
                }
            ]
            // Brightening eases in, dimming eases out (one Transition per direction).
            transitions: [
                Transition {
                    to: "pressed"
                    ColorAnimation { duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
                },
                Transition {
                    from: ""
                    to: "hovered"
                    ColorAnimation { duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
                },
                Transition {
                    ColorAnimation { duration: Theme.durFast; easing.type: Theme.easeExit }
                }
            ]
        }

        // Below the content, so a trailing control (a toggle) gets its own clicks;
        // the rest of the row is this area's.
        MouseArea {
            id: mouse

            anchors.fill: parent
            hoverEnabled: true
            onClicked: root.click()
        }

        // Content, padded `rowPadding`.
        Item {
            id: content

            anchors.fill: parent
            anchors.leftMargin: Theme.rowPadding
            anchors.rightMargin: Theme.rowPadding
            opacity: root.enabled ? 1 : Theme.opacityDisabled

            Item {
                id: lead

                visible: root.icon !== ""
                anchors.verticalCenter: parent.verticalCenter
                width: root.result ? Theme.appChipSize : root.chip ? Theme.chipSize : Theme.iconRow
                height: width

                AppChip {
                    visible: root.result
                    anchors.fill: parent
                    icon: root.icon
                }

                IconChip {
                    visible: root.chip && !root.result
                    anchors.fill: parent
                    icon: root.icon
                    active: root.chipActive
                }

                Icon {
                    visible: !root.chip && !root.result
                    anchors.fill: parent
                    name: root.icon
                    size: Theme.iconRow
                    color: Theme.textPrimary
                }
            }

            Text {
                anchors.left: lead.visible ? lead.right : parent.left
                anchors.leftMargin: lead.visible ? root.gap : 0
                anchors.right: end.left
                anchors.rightMargin: end.width > 0 ? root.gap : 0
                anchors.verticalCenter: parent.verticalCenter
                text: root.label
                elide: Text.ElideRight
                color: Theme.textPrimary
                font.family: Theme.fontFamily
                font.pixelSize: root.result ? Theme.fontEmphasis : Theme.fontRow
                font.weight: root.result && root.selected ? Theme.fontWeightMedium : Theme.fontWeight
            }

            // Right end: status · trailing element · check · (result rows) the ↵ hint.
            Row {
                id: end

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: root.gap

                Text {
                    visible: root.status !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.status
                    color: root.result ? Theme.textTertiary : Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontBody
                    font.weight: Theme.fontWeight
                }

                Item {
                    id: trailingSlot

                    visible: childrenRect.width > 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: childrenRect.width
                    height: childrenRect.height
                }

                Icon {
                    visible: root.checked
                    anchors.verticalCenter: parent.verticalCenter
                    name: "check"
                    size: Theme.iconRow
                    color: Theme.textPrimary
                }

                Text {
                    visible: root.result && root.selected
                    anchors.verticalCenter: parent.verticalCenter
                    text: "↵"
                    color: Theme.textTertiary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontBody
                    font.weight: Theme.fontWeight
                }
            }
        }
    }
}
