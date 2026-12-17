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
    // Inside a Card body: the row draws past `cardPadding` to `rowCardInset` from
    // the card's edge, so its text lines up with the card title (v2 spec §6). Its
    // layout size stays the body's width.
    property bool inCard: false

    default property alias trailing: trailingSlot.data

    readonly property bool hovered: mouse.containsMouse
    readonly property bool pressed: mouse.pressed
    readonly property int bleed: inCard ? Theme.cardPadding - Theme.rowCardInset : 0

    signal clicked

    // Lets a test harness click without a pointer.
    function click(): void {
        root.clicked();
    }

    implicitWidth: Theme.cardWidth - 2 * Theme.cardPadding
    implicitHeight: Theme.rowHeight

    Item {
        id: face

        anchors.fill: parent
        anchors.leftMargin: -root.bleed
        anchors.rightMargin: -root.bleed

        Rectangle {
            id: fill

            anchors.fill: parent
            radius: Theme.radiusRow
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
                width: root.chip ? Theme.chipSize : Theme.iconRow
                height: width

                IconChip {
                    visible: root.chip
                    anchors.fill: parent
                    icon: root.icon
                    active: root.chipActive
                }

                Icon {
                    visible: !root.chip
                    anchors.fill: parent
                    name: root.icon
                    size: Theme.iconRow
                    color: Theme.textPrimary
                }
            }

            Text {
                anchors.left: lead.visible ? lead.right : parent.left
                anchors.leftMargin: lead.visible ? Theme.rowGap : 0
                anchors.right: end.left
                anchors.rightMargin: end.width > 0 ? Theme.rowGap : 0
                anchors.verticalCenter: parent.verticalCenter
                text: root.label
                elide: Text.ElideRight
                color: Theme.textPrimary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontRow
                font.weight: Theme.fontWeight
            }

            // Right end: status · trailing element · check.
            Row {
                id: end

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.rowGap

                Text {
                    visible: root.status !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.status
                    color: Theme.textSecondary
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
            }
        }
    }
}
