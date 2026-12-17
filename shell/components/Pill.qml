import QtQuick
import qs.theme

// "Button with text" (components.md): an outlined, see-through pill holding text,
// one icon, or any content (e.g. the quick-settings icon row).
Rectangle {
    id: root

    // "wide" | "narrow" (bar) or "compact" (inside cards).
    property string size: "narrow"
    // Set by the parent context. Inside a card: radiusCard (inner radius rule).
    property bool inCard: false
    // Over the bar's dark scrim: outlineInBar (design doc §1.2).
    property bool onScrim: false

    // Content: set `text`, or `icon`, or put items inside the Pill.
    property string text
    property string icon
    default property alias content: slot.data

    readonly property bool compact: size === "compact"
    readonly property bool hovered: mouse.containsMouse
    readonly property bool pressed: mouse.pressed
    // Pointer x inside the pill, for content that splits it into parts (quick settings).
    readonly property real pointerX: mouse.mouseX

    signal clicked
    signal rightClicked
    // Wheel steps in degrees, as WheelEvent.angleDelta.y (positive = up).
    signal scrolled(real delta)

    implicitWidth: size === "wide" ? Theme.pillWideWidth
                 : size === "narrow" ? Theme.pillNarrowWidth
                 : Theme.pillCompactWidth
    implicitHeight: compact ? Theme.pillCompactHeight : Theme.pillHeight

    radius: inCard ? Theme.radiusCard : Theme.radiusPill(height)
    color: "transparent" // components.md: fill transparent, shows what's behind
    border.width: Theme.stroke
    border.color: onScrim ? Theme.outlineInBar : Theme.outline

    // Press: the whole pill shrinks (easeExit), then springs back (easeEnter).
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

    Item {
        id: contentBox

        // Fills the pill so hover scales the content about the pill's center.
        anchors.fill: parent
        opacity: root.enabled ? 1 : Theme.opacityDisabled

        // Hover: the content grows (easeEnter) and settles back (easeExit).
        states: State {
            name: "hovered"
            when: root.hovered
            PropertyChanges { contentBox.scale: Theme.scaleHover }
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

        Text {
            anchors.centerIn: parent
            visible: root.text !== ""
            text: root.text
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontLabel
            font.weight: Theme.fontWeight
        }

        Icon {
            anchors.centerIn: parent
            visible: root.text === "" && root.icon !== ""
            name: root.icon
            size: root.compact ? Theme.iconRow : Theme.iconPill
        }

        Item {
            id: slot

            anchors.centerIn: parent
            width: childrenRect.width
            height: childrenRect.height
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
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
