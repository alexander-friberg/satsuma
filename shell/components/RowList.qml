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
// model: an array of { icon, label, status, trailingIcon, chip, active, checked,
// header, separatorBefore } (all optional). `trailingIcon` (e.g. "lock") is drawn
// in textTertiary; `chip` puts the icon in an IconChip, `active` makes the chip
// green; `checked` adds a check. `header` puts a section label above the row
// (`cardSectionGap` above it unless it is the first, `cardLabelGap` below);
// `separatorBefore` a separator between row groups (`rowGroupGap` either side).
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
    // The launcher's result rows (ListRow.result, #99).
    property bool result: false
    readonly property int rowHeight: root.result ? Theme.resultRowHeight : Theme.rowHeight
    // Optional content shown under one row, pushing the rows below it down (the
    // Wi-Fi card's password field, #70). -1 / null: none.
    property int expandedIndex: -1
    property Component expansion: null

    readonly property int count: rows.count
    // Height of a plain row and its spacing (headers and separators add to it).
    readonly property int pitch: root.rowHeight + Theme.rowSpacing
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

    // Bottom of row `index` (clamped to the rows there are), with what's above it:
    // the owner's scroll height for "about N rows".
    function bottomOf(index: int): real {
        const slot = root.slotAt(index);
        return slot ? slot.y + slot.rowY + root.rowHeight : 0;
    }

    // Row `index`'s slot (clamped), or null; `var`, so its rowY is readable.
    function slotAt(index: int): var {
        return rows.count > 0 && index >= 0 ? rows.itemAt(Math.min(index, rows.count - 1)) : null;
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

                readonly property string header: slot.modelData.header ?? ""
                readonly property bool separated: slot.modelData.separatorBefore ?? false
                // The row's y inside the slot (for the cursor).
                readonly property real rowY: row.y

                width: column.width
                spacing: Theme.rowSpacing

                // Section label, `cardSectionGap` below the rows before it.
                Item {
                    visible: slot.header !== ""
                    width: slot.width
                    height: label.y + label.height + Theme.cardLabelGap - Theme.rowSpacing

                    SectionLabel {
                        id: label

                        y: slot.index > 0 ? Theme.cardSectionGap - Theme.rowSpacing : 0
                        text: slot.header
                    }
                }

                // Separator between row groups, `rowGroupGap` either side (the
                // column's `rowSpacing` is part of each gap).
                Separator {
                    visible: slot.separated
                    width: slot.width
                    gapAbove: Theme.rowGroupGap - Theme.rowSpacing
                    gapBelow: Theme.rowGroupGap - Theme.rowSpacing
                }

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
                    result: root.result
                    selected: slot.index === root.currentIndex && root.cursorVisible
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

        // Where the current row is (headers, separators and an expansion above it
        // push it down). `rows.count` re-reads the slot once it exists. Moves by
        // `slide`, not by binding, so a jump in from "no selection" doesn't slide in
        // from the top.
        readonly property var slot: rows.count > 0 ? root.slotAt(root.currentIndex) : null
        readonly property real target: highlight.slot ? highlight.slot.y + highlight.slot.rowY : 0
        readonly property bool shown: root.currentIndex >= 0 && root.count > 0

        z: -1
        x: -root.bleed
        width: root.width + 2 * root.bleed
        height: root.rowHeight
        radius: root.result ? Theme.radiusResultRow : Theme.radiusRow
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
