import QtQuick
import qs.theme

// One row of a list (components-extended.md → List row): icon · label · optional
// status · optional trailing element. Controlled: the owner (or RowList) sets
// `selected`; a click emits `clicked()`. Hover shows the outline at 50%.
//
// Trailing element: put it inside the row, e.g. `ListRow { Switch { compact: true } }`.
Item {
    id: root

    property string icon
    property string label
    property string status
    property bool selected: false
    // False inside a RowList, which draws one sliding selection outline instead.
    property bool showSelected: true
    // Inside a Card body: the row draws past `cardPadding` to `rowCardInset` from
    // the card's edge (Alex, #5). Its layout size stays the body's width.
    property bool inCard: false
    // Over the bar's dark scrim: outlineInBar (design doc §1.2).
    property bool onScrim: false

    default property alias trailing: trailingSlot.data

    readonly property bool hovered: mouse.containsMouse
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

        // Below the content, so a trailing control (compact switch) gets its own
        // clicks; the rest of the row is this area's.
        MouseArea {
            id: mouse

            anchors.fill: parent
            hoverEnabled: true
            onClicked: root.click()
        }

        SelectOutline {
            anchors.fill: parent
            selected: root.selected
            hovered: root.hovered
            showSelected: root.showSelected
            onScrim: root.onScrim
        }

        // Content, padded `rowPadding` inside the stroke.
        Item {
            id: content

            anchors.fill: parent
            anchors.leftMargin: Theme.stroke + Theme.rowPadding
            anchors.rightMargin: Theme.stroke + Theme.rowPadding
            opacity: root.enabled ? 1 : Theme.opacityDisabled

            Icon {
                id: glyph

                visible: root.icon !== ""
                anchors.verticalCenter: parent.verticalCenter
                name: root.icon
                size: Theme.iconRow
            }

            Text {
                anchors.left: glyph.visible ? glyph.right : parent.left
                anchors.leftMargin: glyph.visible ? Theme.rowGap : 0
                anchors.right: statusText.visible ? statusText.left
                             : trailingSlot.width > 0 ? trailingSlot.left
                             : parent.right
                anchors.rightMargin: statusText.visible || trailingSlot.width > 0 ? Theme.rowGap : 0
                anchors.verticalCenter: parent.verticalCenter
                text: root.label
                elide: Text.ElideRight
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontLabel
                font.weight: Theme.fontWeight
            }

            Text {
                id: statusText

                visible: root.status !== ""
                anchors.right: trailingSlot.width > 0 ? trailingSlot.left : parent.right
                anchors.rightMargin: trailingSlot.width > 0 ? Theme.rowGap : 0
                anchors.verticalCenter: parent.verticalCenter
                text: root.status
                color: Theme.textMuted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSmall
                font.weight: Theme.fontWeight
            }

            Item {
                id: trailingSlot

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: childrenRect.width
                height: childrenRect.height
            }
        }

    }
}
