import QtQuick
import qs.theme

// A workspace dot (bar-inactive.md → Workspace dots; v2, #97): a `dotSize` circle in
// `dotInactive`; the workspace on screen is a `dotActiveWidth` capsule in
// `dotActive`. The width grows (durNormal, easeEnter) and shrinks back (easeExit);
// the colour crossfades with it. The states live on the inner face, so an owner
// can give the dot its own states (WorkspaceDots: appear / leave).
Item {
    id: root

    property bool active: false

    implicitWidth: face.width
    implicitHeight: Theme.dotSize
    width: face.width
    height: Theme.dotSize

    Rectangle {
        id: face

        width: Theme.dotSize
        height: parent.height
        radius: height / 2
        color: Theme.dotInactive

        states: State {
            name: "active"
            when: root.active
            PropertyChanges {
                face.width: Theme.dotActiveWidth
                face.color: Theme.dotActive
            }
        }
        // One Transition per direction (see Pill.qml).
        transitions: [
            Transition {
                to: "active"
                NumberAnimation { property: "width"; duration: Theme.durNormal; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
                ColorAnimation { duration: Theme.durNormal; easing.type: Theme.easeExit }
            },
            Transition {
                from: "active"
                NumberAnimation { property: "width"; duration: Theme.durNormal; easing.type: Theme.easeExit }
                ColorAnimation { duration: Theme.durNormal; easing.type: Theme.easeExit }
            }
        ]
    }
}
