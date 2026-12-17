pragma ComponentBehavior: Bound

import QtQuick
import qs.theme

// The search input (v2 spec §6 → Search field; #95): a full pill `searchHeight`
// high, fill `fillHover`, a 1 px `glassBorder` hairline; the glyph `iconSearch` in
// `iconMuted`, input `fontInput`, placeholder `textTertiary`. Focused as soon as it
// is shown; ↑/↓, Enter and Esc go to the owner (the result list).
Rectangle {
    id: root

    property alias text: input.text
    property string placeholder: "Search apps"
    // Leading glyph; "lock" for the Wi-Fi password field (#70).
    property string icon: "search"
    // Hide the typed text (dots), for passwords (#70).
    property bool password: false
    // Inside a card body (the Wi-Fi password field): `radiusRow`, like the rows
    // around it. Only the launcher's field is the full pill (design doc §1.1).
    property bool inCard: false

    // ↑ = -1, ↓ = +1.
    signal navigate(int delta)
    signal accepted
    signal cancelled

    function focusInput(): void {
        input.forceActiveFocus();
    }

    implicitWidth: Theme.launcherWidth - 2 * Theme.cardPadding
    implicitHeight: Theme.searchHeight

    radius: root.inCard ? Theme.radiusRow : Theme.radiusPill(height)
    color: Theme.fillHover
    border.width: Theme.strokeDivider
    border.color: Theme.glassBorder

    onVisibleChanged: {
        if (visible)
            focusInput();
    }
    Component.onCompleted: {
        if (visible)
            focusInput();
    }

    Icon {
        id: glyph

        x: Theme.searchPadding
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        size: Theme.iconSearch
        color: Theme.iconMuted
    }

    TextInput {
        id: input

        anchors.left: glyph.right
        anchors.leftMargin: Theme.searchGap
        anchors.right: parent.right
        anchors.rightMargin: Theme.searchPadding
        anchors.verticalCenter: parent.verticalCenter
        clip: true
        echoMode: root.password ? TextInput.Password : TextInput.Normal
        color: Theme.textPrimary
        selectionColor: Theme.fillSelected
        selectedTextColor: Theme.textPrimary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontInput
        font.weight: Theme.fontWeight

        Keys.onUpPressed: root.navigate(-1)
        Keys.onDownPressed: root.navigate(1)
        Keys.onEscapePressed: root.cancelled()
        onAccepted: root.accepted()

        // Restart the blink on typing, so the caret is visible while it moves.
        onTextChanged: blink.restartOn()
        onCursorPositionChanged: blink.restartOn()

        cursorDelegate: Rectangle {
            width: Theme.caretWidth
            height: Theme.caretHeight
            color: Theme.textPrimary
            visible: input.activeFocus && blink.on
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text === ""
            text: root.placeholder
            color: Theme.textTertiary
            font: input.font
        }
    }

    // Caret blink: on/off steps of caretBlink ms (not an animation). Steady when
    // caretBlink is 0 (reducedMotion).
    Timer {
        id: blink

        property bool on: true

        function restartOn(): void {
            on = true;
            if (running)
                restart();
        }

        interval: Theme.caretBlink
        repeat: true
        running: Theme.caretBlink > 0 && input.activeFocus
        onRunningChanged: on = true
        onTriggered: on = !on
    }
}
