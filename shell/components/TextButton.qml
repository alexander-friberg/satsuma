import QtQuick
import qs.theme

// Small text button (v2 spec §6 → Text button; #95): `buttonHeight`, padding
// `buttonPadding` left and right, `radiusButton`, label `fontBody` 500
// `textPrimary`. Fill `fillButton`, hovered `fillButtonHover`, pressed
// `fillButtonPressed` (durFast; brighter = easeEnter, back = easeExit).
Item {
    id: root

    property string text

    readonly property bool hovered: mouse.containsMouse
    readonly property bool pressed: mouse.pressed

    signal clicked

    implicitWidth: label.implicitWidth + 2 * Theme.buttonPadding
    implicitHeight: Theme.buttonHeight
    opacity: root.enabled ? 1 : Theme.opacityDisabled

    Rectangle {
        id: face

        anchors.fill: parent
        radius: Theme.radiusButton
        color: Theme.fillButton

        states: [
            State {
                name: "pressed"
                when: root.pressed
                PropertyChanges { face.color: Theme.fillButtonPressed }
            },
            State {
                name: "hovered"
                when: root.hovered
                PropertyChanges { face.color: Theme.fillButtonHover }
            }
        ]
        // One Transition per direction: brightening eases in, dimming eases out.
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

    Text {
        id: label

        anchors.centerIn: parent
        text: root.text
        color: Theme.textPrimary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontBody
        font.weight: Theme.fontWeightMedium
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
