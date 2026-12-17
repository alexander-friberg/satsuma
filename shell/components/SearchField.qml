pragma ComponentBehavior: Bound

import QtQuick
import qs.theme

// The launcher's search input (components-extended.md → Search field): a full pill
// at bar scale, the one exception to the inner radius rule. Focused as soon as it
// is shown; ↑/↓, Enter and Esc go to the owner (the result list).
Rectangle {
    id: root

    property alias text: input.text
    property string placeholder: "Search apps"
    // Leading glyph; "lock" for the Wi-Fi password field (#70).
    property string icon: "search"
    // Hide the typed text (dots), for passwords (#70).
    property bool password: false
    // Inside a card body (the Wi-Fi password field): `radiusCard`, by the inner radius
    // rule. Only the launcher's field, in the title slot, is the full pill (§1.1).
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

    radius: root.inCard ? Theme.radiusCard : Theme.radiusPill(height)
    color: "transparent" // no fill: the outline only
    border.width: Theme.stroke
    border.color: Theme.outline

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

        x: Theme.stroke + Theme.searchPadding
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        size: Theme.iconCard
    }

    TextInput {
        id: input

        anchors.left: glyph.right
        anchors.leftMargin: Theme.searchGap
        anchors.right: parent.right
        anchors.rightMargin: Theme.stroke + Theme.searchPadding
        anchors.verticalCenter: parent.verticalCenter
        clip: true
        echoMode: root.password ? TextInput.Password : TextInput.Normal
        color: Theme.text
        selectionColor: Theme.outline
        selectedTextColor: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSearch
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
            color: Theme.text
            visible: input.activeFocus && blink.on
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text === ""
            text: root.placeholder
            color: Theme.textMuted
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
