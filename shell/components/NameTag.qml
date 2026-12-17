import QtQuick
import qs.theme

// A small name tag (v2 spec §4, #98): `text` in `fontCaption` on a `glassFill` chip,
// `nameTagHeight` high, padding `nameTagPadding`, radius `radiusNameTag`, 1 px
// `glassBorder`. Fades in while `shown` (durFast / easeExit). The hovered arc
// icon's app name. Hidden when there is no text.
Rectangle {
    id: root

    property string text
    property bool shown: false

    visible: root.text !== ""
    implicitWidth: label.implicitWidth + 2 * Theme.nameTagPadding
    implicitHeight: Theme.nameTagHeight
    radius: Theme.radiusNameTag
    color: Theme.glassFill
    border.width: Theme.strokeDivider
    border.color: Theme.glassBorder
    opacity: root.shown ? 1 : 0

    Behavior on opacity {
        NumberAnimation { duration: Theme.durFast; easing.type: Theme.easeExit }
    }

    Text {
        id: label

        anchors.centerIn: parent
        text: root.text
        color: Theme.textPrimary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontCaption
        font.weight: Theme.fontWeight
    }
}
