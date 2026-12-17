import QtQuick
import qs.theme

// The container every popup uses (components.md → Card, cards.md): outline,
// `surface` fill, title row, divider, body. A plain Item; the surface it lives on
// and its placement belong to the card host (#23).
//
// Usage: set `title` (or `titleItem`), put the body inside, call open()/close().
// The body stays at `cardPadding`; list rows draw past it themselves (#7).
Item {
    id: root

    property string title
    // Replaces the title text, full width (the launcher's search field).
    property Item titleItem: null
    // Rightmost title-row control: "close" (x), "switch" (toggle cards), "none".
    property string titleControl: "close"
    property bool showMenu: false
    // Square and minus; the x is their "exit", so it isn't doubled.
    property bool showWindowControls: false
    // Toggle cards: the master switch, controlled by the owner (see Switch.qml).
    property bool switchChecked: false
    property bool switchEnabled: true
    // Collapsed to the title row (the minus control toggles it).
    property bool minimized: false
    // Where the card grows from, in card coordinates; set by the opener.
    property point origin: Qt.point(width / 2, height)

    // Switching straight to another card (cards.md: exit, then enter): open and close
    // run at durFast, so the whole switch stays ≤ durMax (design doc §1.3). Set by
    // the host.
    property bool switching: false

    default property alias body: bodyBox.data

    readonly property bool isOpen: internal.isOpen

    signal closeRequested
    signal menuRequested
    signal expandRequested
    signal toggled
    // After the close animation has finished: the owner may hide the surface.
    signal closed

    function open(): void {
        closeAnim.stop();
        if (!internal.isOpen && root.opacity === 0) {
            zoom.xScale = Theme.scaleCardOpen;
            zoom.yScale = Theme.scaleCardOpen;
        }
        internal.isOpen = true;
        openAnim.restart();
    }

    function close(): void {
        if (!internal.isOpen)
            return;
        internal.isOpen = false;
        openAnim.stop();
        closeAnim.restart();
    }

    implicitWidth: Theme.cardWidth
    implicitHeight: Theme.cardPadding + titleRow.height + section.height + Theme.cardPadding

    opacity: 0
    visible: opacity > 0

    QtObject {
        id: internal

        property bool isOpen: false
    }

    transform: Scale {
        id: zoom

        origin.x: root.origin.x
        origin.y: root.origin.y
    }

    // Open: grow from scaleCardOpen and fade in (easeEnter).
    ParallelAnimation {
        id: openAnim

        NumberAnimation {
            target: root
            property: "opacity"
            to: 1
            duration: root.switching ? Theme.durFast : Theme.durNormal
            easing.type: Theme.easeEnter
            easing.overshoot: Theme.overshoot
        }
        NumberAnimation {
            target: zoom
            properties: "xScale,yScale"
            to: 1
            duration: root.switching ? Theme.durFast : Theme.durNormal
            easing.type: Theme.easeEnter
            easing.overshoot: Theme.overshoot
        }
    }

    // Close: the reverse with easeExit, then tell the owner.
    SequentialAnimation {
        id: closeAnim

        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "opacity"
                to: 0
                duration: root.switching ? Theme.durFast : Theme.durNormal
                easing.type: Theme.easeExit
            }
            NumberAnimation {
                target: zoom
                properties: "xScale,yScale"
                to: Theme.scaleCardOpen
                duration: root.switching ? Theme.durFast : Theme.durNormal
                easing.type: Theme.easeExit
            }
        }
        ScriptAction {
            script: root.closed()
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusCard
        color: Theme.surface
        border.width: Theme.stroke
        border.color: Theme.outline
    }

    // Title row: title (or titleItem) left, controls right.
    Item {
        id: titleRow

        x: Theme.cardPadding
        y: Theme.cardPadding
        width: root.width - 2 * Theme.cardPadding
        // At least the compact switch; taller content (search field) grows it.
        height: Math.max(Theme.switchCompactSize, titleText.implicitHeight,
                         root.titleItem ? root.titleItem.implicitHeight : 0)

        Text {
            id: titleText

            visible: root.titleItem === null
            anchors.left: parent.left
            anchors.right: controls.left
            anchors.rightMargin: controls.width > 0 ? Theme.cardControlGap : 0
            anchors.verticalCenter: parent.verticalCenter
            text: root.title
            elide: Text.ElideRight
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontTitle
            font.weight: Theme.fontWeight
        }

        Item {
            id: titleSlot

            anchors.left: parent.left
            anchors.right: controls.left
            anchors.rightMargin: controls.width > 0 ? Theme.cardControlGap : 0
            anchors.top: parent.top
            anchors.bottom: parent.bottom
        }

        Row {
            id: controls

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.cardControlGap

            IconButton {
                visible: root.showMenu
                glyph: "menu"
                onClicked: root.menuRequested()
            }
            IconButton {
                visible: root.showWindowControls
                glyph: "square"
                onClicked: root.expandRequested()
            }
            IconButton {
                visible: root.showWindowControls
                glyph: "minus"
                onClicked: root.minimized = !root.minimized
            }
            IconButton {
                visible: root.titleControl === "close" || root.showWindowControls
                glyph: "x"
                onClicked: root.closeRequested()
            }
            Switch {
                visible: root.titleControl === "switch"
                compact: true
                checked: root.switchChecked
                enabled: root.switchEnabled
                onToggled: root.toggled()
            }
        }
    }

    onTitleItemChanged: {
        if (!titleItem)
            return;
        titleItem.parent = titleSlot;
        titleItem.width = Qt.binding(() => titleSlot.width);
        titleItem.y = Qt.binding(() => (titleSlot.height - titleItem.height) / 2);
    }

    // Divider and body. Collapses to nothing when minimized. Spans the full card
    // width so list rows can draw past the padding; clipping is vertical only in
    // practice.
    Item {
        id: section

        // 1 = shown, 0 = minimized.
        property real reveal: 1
        readonly property real fullHeight: Theme.cardDividerGap + Theme.strokeDivider
                                           + Theme.cardDividerGap + bodyBox.height

        y: titleRow.y + titleRow.height
        width: root.width
        height: fullHeight * reveal
        clip: true

        states: State {
            name: "minimized"
            when: root.minimized
            PropertyChanges { section.reveal: 0 }
        }
        // One Transition per direction (no conditional easing, see Pill.qml).
        transitions: [
            Transition {
                to: "minimized"
                NumberAnimation { property: "reveal"; duration: Theme.durNormal; easing.type: Theme.easeExit }
            },
            Transition {
                from: "minimized"
                NumberAnimation { property: "reveal"; duration: Theme.durNormal; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
            }
        ]

        Rectangle {
            x: Theme.cardPadding
            y: Theme.cardDividerGap
            width: titleRow.width
            height: Theme.strokeDivider
            color: Theme.divider
        }

        Item {
            id: bodyBox

            x: Theme.cardPadding
            y: Theme.cardDividerGap + Theme.strokeDivider + Theme.cardDividerGap
            width: titleRow.width
            height: childrenRect.height
        }
    }
}
