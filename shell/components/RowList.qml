pragma ComponentBehavior: Bound

import QtQuick
import qs.theme

// A list of ListRows with keyboard selection (v2 spec §6 → List row; #95). A
// keyboard cursor sits on `currentIndex`: one `fillControl` plate per list that
// slides between rows (durFast, easeEnter). It shows only while `cursorVisible`
// (by default while the list has keyboard focus), so a card that just shows a
// list shows no cursor; which item is active is the chip or check's job. ↑/↓ move
// the cursor (clamped); Enter or a click emits `activated(index)`.
//
// model: an array of { icon, label, status, trailingIcon, chip, active, checked }
// (all optional). `trailingIcon` (e.g. "lock") is drawn in textTertiary; `chip` puts
// the icon in an IconChip, `active` makes the chip green; `checked` adds a check.
// Keys work while the list has focus (the owner gives it, e.g. `focus: true`); a
// launcher whose search field keeps focus calls moveUp() / moveDown() / activate()
// and sets `cursorVisible`.
Item {
    id: root

    property var model: []
    property int currentIndex: -1
    // Inside a Card body: rows draw past the padding (see ListRow.inCard).
    property bool inCard: false
    // The keyboard cursor plate.
    property bool cursorVisible: root.activeFocus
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
                    chip: slot.modelData.chip ?? false
                    chipActive: slot.modelData.active ?? false
                    checked: slot.modelData.checked ?? false
                    inCard: root.inCard
                    onClicked: root.select(slot.index)

                    Icon {
                        visible: (slot.modelData.trailingIcon ?? "") !== ""
                        name: slot.modelData.trailingIcon ?? ""
                        size: Theme.iconRow
                        color: Theme.textTertiary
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

    // The one cursor plate, as wide as the rows, under them.
    Rectangle {
        id: highlight

        // Where the current row is (an expansion above it pushes it down). Moves by
        // `slide`, not by binding, so a jump in from "no selection" doesn't slide in
        // from the top.
        readonly property real target: Math.max(0, root.currentIndex) * root.pitch
            + (root.expandedIndex >= 0 && root.currentIndex > root.expandedIndex
               ? (rows.itemAt(root.expandedIndex)?.height ?? Theme.rowHeight) - Theme.rowHeight : 0)
        readonly property bool shown: root.currentIndex >= 0 && root.count > 0

        z: -1
        x: -root.bleed
        width: root.width + 2 * root.bleed
        height: Theme.rowHeight
        radius: Theme.radiusRow
        color: Theme.fillControl
        opacity: shown && root.cursorVisible ? 1 : 0

        Behavior on opacity {
            NumberAnimation { duration: Theme.durFast; easing.type: Theme.easeExit }
        }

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
