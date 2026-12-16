import QtQuick
import qs.theme

// A workspace dot (bar-inactive.md → Workspace dots): a filled circle, `dotSize`,
// `dotActive` for the workspace on screen, `dotInactive` for the others.
Rectangle {
    property bool active: false

    implicitWidth: Theme.dotSize
    implicitHeight: Theme.dotSize
    radius: width / 2
    color: active ? Theme.dotActive : Theme.dotInactive
}
