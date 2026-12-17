import QtQuick
import QtQuick.Effects
import qs.theme

// The container every popup uses (v2 spec §6 → Card): frosted glass (`glassFill`,
// blurred behind by Hyprland), a 1 px `glassBorder` hairline, `shadowCard`; title
// row, separator, body. A plain Item; the surface it lives on and its placement
// belong to the card host (#23).
//
// Title row (Alex, #96 Q1): title, an optional trailing item (a value, a text
// button), the master toggle on toggle cards, then the close x. No window controls
// and no hamburger in v2.
//
// Usage: set `title` (or `titleItem`), put the body inside, call open()/close().
// The body stays at `cardPadding`; list rows draw past it themselves (#7).
Item {
    id: root

    property string title
    // Replaces the title text, full width (the launcher's search field).
    property Item titleItem: null
    // Right of the title, before the toggle and the x (e.g. a value, "Clear all").
    property Item trailingItem: null
    // Title-row controls: "close" (x), "switch" (toggle cards: toggle, then x),
    // "none".
    property string titleControl: "close"
    // Toggle cards: the master toggle, controlled by the owner (see Toggle.qml).
    property bool switchChecked: false
    property bool switchEnabled: true
    // Look; the defaults are a card's. The launcher (#99) sets its own radius,
    // padding and shadow, and has no separator under its search field.
    property real padding: Theme.cardPadding
    property real cornerRadius: Theme.radiusCard
    property real shadowY: Theme.shadowCardY
    property real shadowBlur: Theme.shadowCardBlur
    property color shadowColor: Theme.shadowCardColor
    property bool separated: true
    // Where the card grows from, in card coordinates; set by the opener.
    property point origin: Qt.point(width / 2, height)

    // Switching straight to another card (cards.md: exit, then enter): open and close
    // run at durFast, so the whole switch stays ≤ durMax (design doc §1.3). Set by
    // the host.
    property bool switching: false

    default property alias body: bodyBox.data

    readonly property bool isOpen: internal.isOpen

    signal closeRequested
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
    implicitHeight: root.padding + titleRow.height + section.height + root.padding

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

    // The shadow: drawn behind the glass, so it shows faintly through it too.
    RectangularShadow {
        anchors.fill: parent
        offset.y: root.shadowY
        blur: root.shadowBlur
        radius: root.cornerRadius
        color: root.shadowColor
    }

    Rectangle {
        anchors.fill: parent
        radius: root.cornerRadius
        color: Theme.glassFill
        border.width: Theme.strokeDivider
        border.color: Theme.glassBorder
    }

    // Title row: title (or titleItem) left, controls right.
    Item {
        id: titleRow

        x: root.padding
        y: root.padding
        width: root.width - 2 * root.padding
        // cardTitleHeight; taller content (the launcher's search field) grows it.
        height: Math.max(Theme.cardTitleHeight, titleText.implicitHeight,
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
            color: Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontEmphasis
            font.weight: Theme.fontWeightSemiBold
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

            Item {
                id: trailingSlot

                // Takes no room (and no spacing) without a trailing item.
                visible: root.trailingItem !== null
                anchors.verticalCenter: parent.verticalCenter
                width: root.trailingItem ? root.trailingItem.width : 0
                height: root.trailingItem ? root.trailingItem.height : 0
            }
            Toggle {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.titleControl === "switch"
                checked: root.switchChecked
                enabled: root.switchEnabled
                onToggled: root.toggled()
            }
            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.titleControl !== "none"
                glyph: "x"
                onClicked: root.closeRequested()
            }
        }
    }

    // One trailing item at a time: the one it replaces leaves the slot.
    onTrailingItemChanged: {
        for (const c of Array.from(trailingSlot.children)) {
            if (c !== trailingItem)
                c.parent = null;
        }
        if (trailingItem)
            trailingItem.parent = trailingSlot;
    }

    onTitleItemChanged: {
        if (!titleItem)
            return;
        titleItem.parent = titleSlot;
        titleItem.width = Qt.binding(() => titleSlot.width);
        titleItem.y = Qt.binding(() => (titleSlot.height - titleItem.height) / 2);
    }

    // Separator and body. Spans the full card width so list rows can draw past the
    // padding.
    Item {
        id: section

        y: titleRow.y + titleRow.height
        width: root.width
        // Separator space (none without the separator).
        readonly property real bodyTop: root.separated ? Theme.cardDividerGap + Theme.strokeDivider + Theme.cardDividerGap : 0

        height: section.bodyTop + bodyBox.height

        Separator {
            visible: root.separated
            x: root.padding
            width: titleRow.width
            gapAbove: Theme.cardDividerGap
        }

        Item {
            id: bodyBox

            x: root.padding
            y: section.bodyTop
            width: titleRow.width
            height: childrenRect.height
        }
    }
}
