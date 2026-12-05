import QtQuick
import qs.theme

// Value slider and read-only meter (components-extended.md → Slider).
// Controlled: the owner sets `value` (0–1) from the service; user input emits
// `moved(newValue)`. (A property named `value` already emits valueChanged whenever
// the owner sets it, so user input gets its own signal.)
Item {
    id: root

    // Card size (sliderCompactHeight, radiusCard) or bar size (pillHeight, pill).
    property bool compact: false
    property real value: 0
    // The meter: same look, no input (battery health).
    property bool readOnly: false
    // Over the bar's dark scrim: outlineInBar (design doc §1.2).
    property bool onScrim: false
    // Card size only (Alex, #6: no icon or value at bar size for now).
    property string icon
    property bool showValue: false

    signal moved(real newValue)

    readonly property bool hasIcon: compact && icon !== ""
    readonly property bool hasValue: compact && showValue
    readonly property int inset: compact ? Theme.sliderCompactInset : Theme.sliderInset

    // What the value text shows: the pointer while dragging, otherwise `value`.
    readonly property real shown: dragging ? dragValue : clamp(value)

    property bool dragging: false
    property real dragValue: 0

    function clamp(v: real): real {
        return Math.max(0, Math.min(1, v));
    }

    implicitWidth: Theme.cardWidth - 2 * Theme.cardPadding
    implicitHeight: compact ? Theme.sliderCompactHeight : Theme.pillHeight

    Icon {
        visible: root.hasIcon
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        size: Theme.iconCard
        opacity: root.enabled ? 1 : Theme.opacityDisabled
    }

    Rectangle {
        id: track

        x: root.hasIcon ? Theme.iconCard + Theme.sliderGap : 0
        width: root.width - x - (root.hasValue ? Theme.sliderGap + Theme.sliderValueWidth : 0)
        height: root.height
        radius: root.compact ? Theme.radiusCard : Theme.radiusPill(height)
        color: "transparent" // no fill: the outline only
        border.width: Theme.stroke
        border.color: root.onScrim ? Theme.outlineInBar : Theme.outline

        // The area the fill may cover: inside the outline, minus the inset.
        Item {
            id: area

            anchors.fill: parent
            anchors.margins: Theme.stroke + root.inset

            Rectangle {
                id: fill

                // `glide` follows `value` with durFast / easeExit (clicks, scrolls,
                // the service). While dragging the fill shows the pointer instead,
                // with no lag; glide stops animating then, so it is already at the
                // owner's value on release.
                property real glide: root.clamp(root.value)
                Behavior on glide {
                    enabled: !root.dragging
                    NumberAnimation { duration: Theme.durFast; easing.type: Theme.easeExit }
                }
                readonly property real level: root.dragging ? root.dragValue : glide

                visible: level > 0
                height: area.height
                // Linear in the value, but never shorter than a circle (a dot).
                width: Math.max(height, level * area.width)
                radius: Theme.radiusPill(height)
                color: Theme.switchNeutral
                opacity: root.enabled ? 1 : Theme.opacityDisabled
            }
        }

        MouseArea {
            id: mouse

            // Wheel notches arrive in angleDelta units of 120 (Qt's QWheelEvent);
            // touchpads send smaller deltas, which add up here.
            readonly property int notch: 120
            property real wheelAcc: 0

            function valueAt(x: real): real {
                return root.clamp((x - area.x) / area.width);
            }

            // Click: jump (the fill glides there). Drag: follow the pointer.
            function press(x: real): void {
                root.moved(valueAt(x));
            }
            function dragTo(x: real): void {
                root.dragValue = valueAt(x);
                root.dragging = true;
                root.moved(root.dragValue);
            }
            function release(): void {
                root.dragging = false;
            }
            function wheelBy(dy: real): void {
                wheelAcc += dy;
                const steps = Math.trunc(wheelAcc / notch);
                if (steps === 0)
                    return;
                wheelAcc -= steps * notch;
                const next = root.clamp(root.value + steps * Theme.scrollStep);
                if (next !== root.value)
                    root.moved(next);
            }

            anchors.fill: parent
            enabled: !root.readOnly

            onPressed: event => press(event.x)
            onPositionChanged: event => {
                if (pressed)
                    dragTo(event.x);
            }
            onReleased: release()
            onCanceled: release()
            onWheel: event => wheelBy(event.angleDelta.y)
        }
    }

    Text {
        visible: root.hasValue
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.sliderValueWidth
        horizontalAlignment: Text.AlignRight
        text: Math.round(root.shown * 100) + "%"
        color: Theme.text
        opacity: root.enabled ? 1 : Theme.opacityDisabled
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontLabel
        font.weight: Theme.fontWeight
    }
}
