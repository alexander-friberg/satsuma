import QtQuick
import qs.theme

// One tile of a three-way choice (components-extended.md → Profile tile): icon
// over label. Controlled: the owner sets `selected`; a click emits `clicked()`.
// Hover shows the outline at 50%, as on list rows (Alex, #7). The owner lays out
// three tiles in a Row with `tileGap` spacing; in a card the row runs to
// `rowCardInset` from the card's edge, so each tile is a third of that width.
Item {
    id: root

    property string icon
    property string label
    property bool selected: false
    property bool onScrim: false

    readonly property bool hovered: mouse.containsMouse

    signal clicked

    function click(): void {
        root.clicked();
    }

    implicitWidth: (Theme.cardWidth - 2 * Theme.rowCardInset - 2 * Theme.tileGap) / 3
    implicitHeight: Theme.tileHeight

    SelectOutline {
        anchors.fill: parent
        selected: root.selected
        hovered: root.hovered
        onScrim: root.onScrim
    }

    Column {
        anchors.centerIn: parent
        spacing: Theme.tileGap
        opacity: root.enabled ? 1 : Theme.opacityDisabled

        Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            name: root.icon
            size: Theme.iconRow
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.label
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontTiny
            font.weight: Theme.fontWeight
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.click()
    }
}
