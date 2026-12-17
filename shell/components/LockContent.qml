pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.theme

// What the lock screen shows (#76; restyled with v2 parts in #101, Q1): the
// wallpaper (or `scrim`) with the active state's Backdrop over it, the active clock
// (44 / 300) centred at `lockClockY` with the date under it as in the active bar,
// and the v2 search field as the password field (`lock` glyph, dots) `lockGap` below
// the date, on a `glassFill` pill. Enter emits `submitted(password)`; the owner checks it and calls fail()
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

    // The active bar's clock: `fontClockLarge`, light, `textPrimary`.
    Text {
        id: time

        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * Theme.lockClockY - height / 2
        text: Qt.formatTime(clock.date, "HH:mm")
        color: Theme.textPrimary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontClockLarge
        font.weight: Theme.fontWeightLight
    }

    // The date under it, `ddd d MMM`, its baseline as far below the clock's as in
    // the active bar (`clockBaselineBottom` − `dateBaselineBottom`).
    Text {
        id: date

        anchors.horizontalCenter: parent.horizontalCenter
        y: time.y + time.baselineOffset + Theme.clockBaselineBottom - Theme.dateBaselineBottom - date.baselineOffset
        text: Qt.formatDate(clock.date, "ddd d MMM")
        color: Theme.textSecondary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontBody
        font.weight: Theme.fontWeight
    }

    // `glassFill` behind the field (Q1): over the wallpaper the field reads as it
    // does on the launcher's glass card.
    Rectangle {
        anchors.fill: field
        radius: field.radius
        color: Theme.glassFill
    }

    SearchField {
        id: field

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: date.bottom
        anchors.topMargin: Theme.lockGap
        // The launcher's field width.
        width: Theme.launcherWidth - 2 * Theme.launcherPadding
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
