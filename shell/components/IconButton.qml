import QtQuick
import qs.theme

// Glyph button for shell cards only (v2 spec §6): the close `x` in a card's title
// row and a notification tile's dismiss `x` (v2 drops the window controls and the
// hamburger, Alex #96 Q1). A Lucide glyph `iconClose` in `textSecondary`.
Item {
    id: root

    // Lucide name; "x" today.
    property string glyph: "x"
    property int size: Theme.iconClose
    readonly property bool hovered: mouse.containsMouse

    signal clicked

    implicitWidth: size
    implicitHeight: size

    Icon {
        id: icon

        anchors.fill: parent
        name: root.glyph
        size: root.size
        color: Theme.textSecondary
        opacity: root.enabled ? 1 : Theme.opacityDisabled

        // Hover: the glyph grows (easeEnter) and settles back (easeExit).
        // One Transition per direction (see Pill.qml for why not a Behavior).
        states: State {
            name: "hovered"
            when: root.hovered
            PropertyChanges { icon.scale: Theme.scaleHoverGlyph }
        }
        transitions: [
            Transition {
                to: "hovered"
                NumberAnimation { property: "scale"; duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
            },
            Transition {
                from: "hovered"
                NumberAnimation { property: "scale"; duration: Theme.durFast; easing.type: Theme.easeExit }
            }
        ]
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
