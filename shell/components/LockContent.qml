pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.theme

// What the lock screen shows (#76; no mockup, designed from the tokens as Alex
// approved): the wallpaper (or `scrim`) with the active state's Backdrop over it, the
// large clock at `lockClockY`, and a password field (`lock` glyph, dots) `lockGap`
// below it. Enter emits `submitted(password)`; the owner checks it and calls fail()
// on a wrong password (field cleared, the reason as its placeholder). Esc clears the
// field and emits `cancelled`.
Item {
    id: root

    property string wallpaper: ""
    // While the owner checks a password: the field doesn't take another.
    property bool busy: false

    signal submitted(string password)
    signal cancelled

    function fail(reason: string): void {
        root.failure = reason;
        field.text = "";
        field.focusInput();
    }

    function reset(): void {
        root.failure = "";
        field.text = "";
        field.focusInput();
    }

    property string failure: ""

    Rectangle {
        anchors.fill: parent
        color: Theme.scrim
    }

    Image {
        anchors.fill: parent
        visible: root.wallpaper !== ""
        source: root.wallpaper !== "" ? "file://" + root.wallpaper : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    Backdrop {
        anchors.fill: parent
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    Text {
        id: time

        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * Theme.lockClockY - height / 2
        text: Qt.formatTime(clock.date, "hh:mm")
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontClockLarge
        font.weight: Theme.fontWeight
    }

    SearchField {
        id: field

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: time.bottom
        anchors.topMargin: Theme.lockGap
        icon: "lock"
        password: true
        enabled: !root.busy
        placeholder: root.failure !== "" ? root.failure : "Password"
        onAccepted: {
            if (field.text !== "")
                root.submitted(field.text);
        }
        onCancelled: {
            field.text = "";
            root.cancelled();
        }
        onTextChanged: {
            if (field.text !== "")
                root.failure = "";
        }
    }
}
