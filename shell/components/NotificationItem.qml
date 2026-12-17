import QtQuick
import qs.theme

// One notification as a tile (v2 spec §6 → Notification tile; #95): a `fillTile`
// plate (`radiusTile`, padding `tilePaddingV` × `tilePaddingH`) with the app chip
// (`appChipSize`, `radiusChip`, glyph `iconAppChip`) · app name (`fontRow` 600) ·
// age (`fontCaption`, `textTertiary`), the body below (`fontBody`, `textSecondary`,
// 2 lines, then ellipsis), and a dismiss x revealed on hover. Tiles are
// `notificationTileGap` apart; the last has no gap below.
//
// `glass` (the popups, #119): the tile is a surface of its own, `glassFill` with a
// `glassBorder` hairline and `radiusCard`, like a card without its title.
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
    // A free-standing glass tile (popups) instead of a plate inside a card.
    property bool glass: false

    readonly property bool hovered: hover.hovered
    // 0 = collapsed, 1 = shown.
    property real reveal: 1
    // 0 = dismiss x hidden, 1 = shown (drives the x and the age's shift).
    property real reach: dismissOnHover ? 0 : 1

    signal clicked
    // The x was clicked (before the collapse); `dismissed` follows when it's done.
    signal closeClicked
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

    readonly property real fullHeight: content.height + 2 * Theme.tilePaddingV
        + (last ? 0 : Theme.notificationTileGap)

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

    // The tile: slides in from notificationSlide above and fades in with `reveal`.
    Rectangle {
        id: tile

        width: parent.width
        height: content.height + 2 * Theme.tilePaddingV
        y: -Theme.notificationSlide * (1 - root.reveal)
        opacity: Math.max(0, Math.min(1, root.reveal))
        radius: root.glass ? Theme.radiusCard : Theme.radiusTile
        color: root.glass ? Theme.glassFill : Theme.fillTile
        border.width: root.glass ? Theme.strokeDivider : 0
        border.color: Theme.glassBorder
    }

    Item {
        id: content

        x: Theme.tilePaddingH
        y: tile.y + Theme.tilePaddingV
        width: parent.width - 2 * Theme.tilePaddingH
        height: Math.max(chip.height, bodyText.visible ? bodyText.y + bodyText.height : appText.height)
        opacity: tile.opacity

        AppChip {
            id: chip

            icon: root.icon
        }

        Text {
            id: appText

            anchors.left: chip.right
            anchors.leftMargin: Theme.rowGap
            anchors.right: ageText.left
            anchors.rightMargin: Theme.rowGap
            text: root.appName
            elide: Text.ElideRight
            color: Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontRow
            font.weight: Theme.fontWeightSemiBold
        }

        Text {
            id: ageText

            anchors.right: parent.right
            anchors.rightMargin: root.reach * (Theme.iconClose + Theme.rowGap)
            anchors.verticalCenter: appText.verticalCenter
            text: root.age
            color: Theme.textTertiary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontCaption
            font.weight: Theme.fontWeight
        }

        IconButton {
            anchors.right: parent.right
            anchors.verticalCenter: appText.verticalCenter
            glyph: "x"
            opacity: Math.max(0, Math.min(1, root.reach))
            visible: root.reach > 0
            onClicked: {
                root.closeClicked();
                root.dismiss();
            }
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
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody
            font.weight: Theme.fontWeight
        }
    }
}
