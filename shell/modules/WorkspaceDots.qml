pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Workspace dots for one monitor (bar-inactive.md → Workspace dots; v2, #97): one
// dot per occupied workspace plus the active one, sorted by number, `dotPitch`
// apart; the active one is a capsule `dotActiveWidth` wide, which pushes the dots
// after it right (they slide with its width, durNormal). Click
// a dot to switch to it; scroll over the row for the previous / next one. A dot
// scales 0 ↔ 1 as it appears / disappears (`durFast`), then the row re-centers
// (`durNormal`) at the same time: a leaving dot no longer counts for the layout,
// so the whole change stays within `durNormal` (design doc §1.3, `durMax`).
Item {
    id: root

    required property string monitorName
    // The dots to show; the live workspaces by default (tests set fakes).
    property var entries: Workspaces.on(root.monitorName)

    // Dots that stay (leaving ones don't count for the layout), and the active
    // one's slot (-1: none).
    property int staying: 0
    property int activeSlot: -1
    // The active capsule's extra width over a dot.
    readonly property int capsuleExtra: Theme.dotActiveWidth - Theme.dotSize
    readonly property real rowWidth: root.staying > 0
        ? (root.staying - 1) * Theme.dotPitch + Theme.dotSize + (root.activeSlot >= 0 ? root.capsuleExtra : 0) : 0

    // The dot row itself, for the surface's input mask.
    readonly property Item hitArea: row

    implicitWidth: root.rowWidth
    implicitHeight: Theme.dotSize

    // { wsId, active, leaving, slot }: kept in step with `entries` by id, so a dot
    // that goes away can shrink before its row is removed. `slot` = position among
    // the staying dots; a leaving dot keeps its last slot while it shrinks.
    ListModel {
        id: dots
    }

    onEntriesChanged: root.sync()
    Component.onCompleted: root.sync()

    function sync(): void {
        const want = root.entries ?? [];
        for (let i = 0; i < dots.count; i++) {
            const e = want.find(w => w.id === dots.get(i).wsId);
            dots.setProperty(i, "leaving", !e);
            if (e)
                dots.setProperty(i, "active", e.active);
        }
        for (const e of want) {
            let at = 0;
            let found = false;
            for (; at < dots.count; at++) {
                const id = dots.get(at).wsId;
                if (id === e.id) {
                    found = true;
                    break;
                }
                if (id > e.id)
                    break;
            }
            if (!found)
                dots.insert(at, { wsId: e.id, active: e.active, leaving: false, slot: 0 });
        }
        let slot = 0;
        let active = -1;
        for (let i = 0; i < dots.count; i++) {
            if (!dots.get(i).leaving) {
                if (dots.get(i).active)
                    active = slot;
                dots.setProperty(i, "slot", slot++);
            }
        }
        root.staying = slot;
        root.activeSlot = active;
    }

    // A leaving dot finished shrinking.
    function drop(wsId: int): void {
        for (let i = 0; i < dots.count; i++) {
            if (dots.get(i).wsId === wsId && dots.get(i).leaving) {
                dots.remove(i);
                return;
            }
        }
    }

    // Test hook: the dots as laid out, e.g. "1*,3,4-" (* active, - leaving).
    function layout(): string {
        let r = [];
        for (let i = 0; i < dots.count; i++) {
            const d = dots.get(i);
            r.push(d.wsId + (d.active ? "*" : "") + (d.leaving ? "-" : ""));
        }
        return r.join(",");
    }

    Item {
        id: row

        width: root.rowWidth
        height: Theme.dotSize
        // Re-centers when the row grows or shrinks.
        x: (root.width - row.width) / 2

        Behavior on x {
            NumberAnimation {
                duration: Theme.durNormal
                easing.type: Theme.easeEnter
                easing.overshoot: Theme.overshoot
            }
        }

        // Scroll: one step per wheel notch (120 angleDelta units; smaller deltas add up).
        WheelHandler {
            property real acc: 0
            readonly property int notch: 120

            onWheel: event => {
                acc += event.angleDelta.y;
                const steps = Math.trunc(acc / notch);
                acc -= steps * notch;
                for (let i = 0; i < Math.abs(steps); i++) {
                    if (steps < 0)
                        Workspaces.next(root.monitorName);
                    else
                        Workspaces.previous(root.monitorName);
                }
            }
        }

        Repeater {
            model: dots

            Dot {
                id: dot

                required active
                required property int wsId
                required property bool leaving
                required property int slot

                // After the active capsule: pushed right by its extra width.
                x: dot.slot * Theme.dotPitch + (root.activeSlot >= 0 && dot.slot > root.activeSlot ? root.capsuleExtra : 0)
                scale: 0

                Behavior on x {
                    NumberAnimation {
                        duration: Theme.durNormal
                        easing.type: Theme.easeEnter
                        easing.overshoot: Theme.overshoot
                    }
                }

                states: State {
                    name: "shown"
                    when: !dot.leaving
                    PropertyChanges { dot.scale: 1 }
                }
                transitions: [
                    Transition {
                        to: "shown"
                        NumberAnimation { property: "scale"; duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
                    },
                    Transition {
                        from: "shown"
                        SequentialAnimation {
                            NumberAnimation { property: "scale"; duration: Theme.durFast; easing.type: Theme.easeExit }
                            ScriptAction { script: root.drop(dot.wsId) }
                        }
                    }
                ]

                // A little larger than the dot: half the gap on every side.
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -(Theme.dotPitch - Theme.dotSize) / 2
                    enabled: !dot.leaving
                    onClicked: Workspaces.switchTo(dot.wsId)
                }
            }
        }
    }
}
