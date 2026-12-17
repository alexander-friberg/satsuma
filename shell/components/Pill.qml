import QtQuick
import qs.theme

// A bar pill, v2 (spec §4, #98): thin glass, `pillHeight` 36, radius
// `radiusBarPill` 10, fill `glassFillBar` (Hyprland blurs behind the bar layer), a
// 1 px `glassBorderBar` hairline. Content: an `icon` (`iconPill` 16 at
// `pillIconStroke` 1.75), a `text` (`fontRow` 13), both (icon, then text,
// `pillContentGap` apart), or any items put inside. The width is the owner's.
// Press: the pill shrinks (easeExit) and springs back (easeEnter).
Rectangle {
    id: root

    property string text
    property string icon
    default property alias content: slot.data

    readonly property bool hovered: mouse.containsMouse
    readonly property bool pressed: mouse.pressed
    // Pointer x inside the pill, for content that splits it into parts (quick settings).
    readonly property real pointerX: mouse.mouseX

    signal clicked
    signal rightClicked
    // Wheel steps in degrees, as WheelEvent.angleDelta.y (positive = up).
    signal scrolled(real delta)

    implicitHeight: Theme.pillHeight
    radius: Theme.radiusBarPill
    color: Theme.glassFillBar
    border.width: Theme.strokeDivider
    border.color: Theme.glassBorderBar

    // One Transition per direction: a Behavior with a conditional easing would pick
    // the previous direction's curve (the easing binding updates too late).
    states: State {
        name: "pressed"
        when: root.pressed
        PropertyChanges { root.scale: Theme.scalePress }
    }
    transitions: [
        Transition {
            to: "pressed"
            NumberAnimation { property: "scale"; duration: Theme.durFast; easing.type: Theme.easeExit }
        },
        Transition {
            from: "pressed"
            NumberAnimation { property: "scale"; duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
        }
    ]

    Row {
        anchors.centerIn: parent
        spacing: Theme.pillContentGap
        opacity: root.enabled ? 1 : Theme.opacityDisabled

        Item {
            id: slot

            anchors.verticalCenter: parent.verticalCenter
            visible: children.length > 0
            width: childrenRect.width
            height: childrenRect.height
        }

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.icon !== ""
            name: root.icon
            size: Theme.iconPill
            strokeWidth: Theme.lucideStroke(Theme.pillIconStroke, Theme.iconPill)
            color: Theme.textPrimary
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.text !== ""
            text: root.text
            color: Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontRow
            font.weight: Theme.fontWeight
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: event => {
            if (event.button === Qt.RightButton)
                root.rightClicked();
            else
                root.clicked();
        }
        onWheel: event => root.scrolled(event.angleDelta.y)
    }
}
