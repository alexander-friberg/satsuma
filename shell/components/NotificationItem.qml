import QtQuick
import qs.theme

// One notification (components-extended.md → Notification item): glyph · app name
// · age, body below (2 lines, then ellipsis), dismiss x. Items are separated by a
// 1 px rule in `outline`; the last one has none. No outline per item.
//
// Motion: enter() grows the item in (the items below shift down) while the content
// slides from notificationSlide above and fades in; dismiss() collapses it, then
// emits dismissed() so the owner removes it.
Item {
    id: root

    property string icon
    property string appName
    property string age
    property string body
    // No rule below the last item.
    property bool last: false
    // In the card the x is reached by hover; on the sheet it's always shown.
    property bool dismissOnHover: true

    readonly property bool hovered: hover.hovered
    // 0 = collapsed, 1 = shown.
    property real reveal: 1
    // 0 = dismiss x hidden, 1 = shown (drives the x and the age's shift).
    property real reach: dismissOnHover ? 0 : 1

    signal clicked
    signal dismissed

    function enter(): void {
        collapse.stop();
        reveal = 0;
        grow.restart();
    }

    function dismiss(): void {
        if (collapse.running)
            return;
        grow.stop();
        collapse.restart();
    }

    implicitWidth: Theme.cardWidth - 2 * Theme.cardPadding
    implicitHeight: fullHeight * reveal
    clip: true

    readonly property real fullHeight: content.height
        + (last ? 0 : 2 * Theme.notificationGap + Theme.strokeDivider)

    NumberAnimation {
        id: grow

        target: root
        property: "reveal"
        to: 1
        duration: Theme.durNormal
        easing.type: Theme.easeEnter
        easing.overshoot: Theme.overshoot
    }

    SequentialAnimation {
        id: collapse

        NumberAnimation {
            target: root
            property: "reveal"
            to: 0
            duration: Theme.durFast
            easing.type: Theme.easeExit
        }
        ScriptAction {
            script: root.dismissed()
        }
    }

    // Dismiss x on hover: fades in (easeEnter) / out (easeExit), one Transition per
    // direction.
    states: State {
        name: "reached"
        when: root.dismissOnHover && root.hovered
        PropertyChanges { root.reach: 1 }
    }
    transitions: [
        Transition {
            to: "reached"
            NumberAnimation { property: "reach"; duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
        },
        Transition {
            from: "reached"
            NumberAnimation { property: "reach"; duration: Theme.durFast; easing.type: Theme.easeExit }
        }
    ]

    // Passive, so hovering the x still counts as hovering the item.
    HoverHandler {
        id: hover
    }

    // Below the content, so the x takes its own clicks.
    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }

    Item {
        id: content

        width: parent.width
        height: bodyText.visible ? bodyText.y + bodyText.height : appText.height
        y: -Theme.notificationSlide * (1 - root.reveal)
        opacity: Math.max(0, Math.min(1, root.reveal))

        Icon {
            id: glyph

            name: root.icon
            size: Theme.iconRow
        }

        Text {
            id: appText

            anchors.left: glyph.right
            anchors.leftMargin: Theme.rowGap
            anchors.right: ageText.left
            anchors.rightMargin: Theme.rowGap
            text: root.appName
            elide: Text.ElideRight
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontLabel
            font.weight: Theme.fontWeight
        }

        Text {
            id: ageText

            anchors.right: parent.right
            anchors.rightMargin: root.reach * (Theme.iconRow + Theme.rowGap)
            anchors.verticalCenter: appText.verticalCenter
            text: root.age
            color: Theme.textMuted
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontTiny
            font.weight: Theme.fontWeight
        }

        IconButton {
            anchors.right: parent.right
            anchors.verticalCenter: appText.verticalCenter
            size: Theme.iconRow
            glyph: "x"
            opacity: Math.max(0, Math.min(1, root.reach))
            visible: root.reach > 0
            onClicked: root.dismiss()
        }

        Text {
            id: bodyText

            visible: root.body !== ""
            anchors.left: appText.left
            anchors.right: parent.right
            anchors.top: appText.bottom
            anchors.topMargin: Theme.notificationLineGap
            text: root.body
            wrapMode: Text.Wrap
            maximumLineCount: Theme.notificationBodyLines
            elide: Text.ElideRight
            color: Theme.textMuted
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSmall
            font.weight: Theme.fontWeight
        }
    }

    // Rule between items, full width.
    Rectangle {
        visible: !root.last
        y: content.height + Theme.notificationGap
        width: parent.width
        height: Theme.strokeDivider
        color: Theme.outline
    }
}
