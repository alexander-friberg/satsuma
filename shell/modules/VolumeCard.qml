pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Body of the volume card (cards.md → Volume): compact slider with the value, "Mute"
// row with a compact switch (on = muted; off shows red), then "Output" and the
// hardware outputs as list rows, the active one selected; a click switches to it.
Column {
    id: root

    // Lucide glyph for an output, from its name (pure, for tests).
    function glyphOf(label: string): string {
        return /head(phone|set)|earbud|airpod|buds/i.test(label) ? "headphones" : "speaker";
    }

    width: Theme.cardWidth - 2 * Theme.cardPadding
    spacing: Theme.cardItemGap

    Slider {
        width: parent.width
        compact: true
        icon: Audio.muted ? "volume-x" : "volume-2"
        showValue: true
        value: Audio.volume
        enabled: Audio.ready
        onMoved: v => Audio.setVolume(v)
    }

    Item {
        width: parent.width
        height: mute.height

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "Mute"
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontLabel
            font.weight: Theme.fontWeight
        }

        Switch {
            id: mute

            anchors.right: parent.right
            compact: true
            checked: Audio.muted
            enabled: Audio.ready
            onToggled: Audio.toggleMute()
        }
    }

    // "Output" and its rows; the section gap replaces the item gap above it.
    Column {
        visible: Audio.outputs.length > 0
        width: parent.width
        topPadding: Theme.cardSectionGap - Theme.cardItemGap
        spacing: Theme.cardLabelGap

        Text {
            text: "Output"
            color: Theme.textMuted
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSmall
            font.weight: Theme.fontWeight
        }

        RowList {
            width: parent.width
            inCard: true
            model: Audio.outputs.map(o => ({ icon: root.glyphOf(o.label), label: o.label, status: o.active ? "active" : "" }))
            currentIndex: Audio.outputs.findIndex(o => o.active)
            onActivated: i => Audio.setOutput(Audio.outputs[i].id)
        }
    }
}
