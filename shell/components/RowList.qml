pragma ComponentBehavior: Bound

import QtQuick
import qs.theme

// A list of ListRows with keyboard selection (components-extended.md → List row,
// "In a list"). One selection outline per list sits on `currentIndex` and slides
// between rows (durFast, easeEnter; Alex, #7). The owner starts it on the active
// item; ↑/↓ move it (clamped); Enter or a click emits `activated(index)`.
//
// model: an array of { icon, label, status, trailingIcon } (all optional strings).
// `trailingIcon` (e.g. "lock") is drawn in textMuted, as in cards.png.
// Keys work while the list has focus (the owner gives it, e.g. `focus: true`); a
// launcher whose search field keeps focus calls moveUp() / moveDown() / activate().
Item {
    id: root

    property var model: []
    property int currentIndex: -1
    // Inside a Card body: rows draw past the padding (see ListRow.inCard).
    property bool inCard: false
    property bool onScrim: false
    // Optional content shown under one row, pushing the rows below it down (the
    // Wi-Fi card's password field, #70). -1 / null: none.
    property int expandedIndex: -1
    property Component expansion: null

    readonly property int count: rows.count
    readonly property int pitch: Theme.rowHeight + Theme.rowSpacing
    readonly property int bleed: inCard ? Theme.cardPadding - Theme.rowCardInset : 0

    signal activated(int index)

    function moveUp(): void {
        if (root.count > 0)
            root.currentIndex = Math.max(0, root.currentIndex - 1);
    }

    function moveDown(): void {
        if (root.count > 0)
            root.currentIndex = Math.min(root.count - 1, root.currentIndex + 1);
    }

    function activate(): void {
        if (root.currentIndex >= 0 && root.currentIndex < root.count)
            root.activated(root.currentIndex);
    }

    function select(index: int): void {
        root.currentIndex = index;
        root.activate();
    }

    implicitWidth: Theme.cardWidth - 2 * Theme.cardPadding
    implicitHeight: column.height

    Keys.onUpPressed: moveUp()
    Keys.onDownPressed: moveDown()
    Keys.onReturnPressed: activate()
    Keys.onEnterPressed: activate()

    // The model shrank under the selection: keep it on the last row.
    onCountChanged: {
        if (root.currentIndex >= root.count)
            root.currentIndex = root.count - 1;
    }

    Column {
        id: column

        width: parent.width
        spacing: Theme.rowSpacing

        Repeater {
            id: rows

            model: root.model

            Column {
                id: slot

                required property var modelData
                required property int index

                width: column.width
                spacing: Theme.rowSpacing

                ListRow {
                    id: row

                    width: slot.width
                    icon: slot.modelData.icon ?? ""
                    label: slot.modelData.label ?? ""
                    status: slot.modelData.status ?? ""
                    selected: slot.index === root.currentIndex
                    showSelected: false
                    inCard: root.inCard
                    onScrim: root.onScrim
                    onClicked: root.select(slot.index)

                    Icon {
                        visible: (slot.modelData.trailingIcon ?? "") !== ""
                        name: slot.modelData.trailingIcon ?? ""
                        size: Theme.iconRow
                        color: Theme.textMuted
                    }
                }

                Loader {
                    width: slot.width
                    active: slot.index === root.expandedIndex && root.expansion !== null
                    visible: active
                    sourceComponent: root.expansion
                }
            }
        }
    }

    // The one selection outline, as wide as the rows' outlines.
    SelectOutline {
        id: highlight

        // Where the current row is (an expansion above it pushes it down). Moves by
        // `slide`, not by binding, so a jump in from "no selection" doesn't slide in
        // from the top.
        readonly property real target: Math.max(0, root.currentIndex) * root.pitch
            + (root.expandedIndex >= 0 && root.currentIndex > root.expandedIndex
               ? (rows.itemAt(root.expandedIndex)?.height ?? Theme.rowHeight) - Theme.rowHeight : 0)
        readonly property bool shown: root.currentIndex >= 0 && root.count > 0

        x: -root.bleed
        width: root.width + 2 * root.bleed
        height: Theme.rowHeight
        selected: shown
        onScrim: root.onScrim

        onTargetChanged: {
            if (highlight.opacity === 0) {
                slide.stop();
                highlight.y = target;
            } else {
                slide.to = target;
                slide.restart();
            }
        }
        Component.onCompleted: y = target

        // Moving into place: easeEnter.
        NumberAnimation {
            id: slide

            target: highlight
            property: "y"
            duration: Theme.durFast
            easing.type: Theme.easeEnter
            easing.overshoot: Theme.overshoot
        }
    }
}
